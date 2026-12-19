"""Live synthetic checks. Never print addresses, codes, tokens or responses."""
import json
import secrets
import ssl
import subprocess
import unittest
import urllib.error
import urllib.request
from datetime import datetime, timezone, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
DLL = HERE / "bin/Debug/net8.0/Miudoo.dll"


def address():
    return secrets.token_hex(8) + "@example.test"


def post(endpoint, data, token=None, expected=200):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    req = urllib.request.Request("https://127.0.0.1:17843/v1/" + endpoint, json.dumps(data).encode(), headers)
    context = ssl.create_default_context(cafile=str(ROOT / ".scratch/astra-server/public.pem"))
    try:
        with urllib.request.urlopen(req, context=context, timeout=10) as response:
            status, body = response.status, json.load(response)
    except urllib.error.HTTPError as error:
        status, body = error.code, None
    if status != expected:
        raise AssertionError(f"{endpoint}: HTTP {status} instead of {expected}")
    return body


def mailbox(email):
    return subprocess.run(["dotnet", DLL, "mailbox"], input=email, capture_output=True,
                          text=True, timeout=15, check=True).stdout.strip()


def login(email):
    post("code", {"email": email})
    pin = mailbox(email)
    return post("login", {"email": email, "code": pin, "adult": True, "authority": True})


class IdentityTests(unittest.TestCase):
    def test_one_use_session_revocation_and_recovery(self):
        email = address()
        account = login(email)
        post("login", {"email": email, "code": "", "adult": True, "authority": True}, expected=401)
        recovered = login(email)
        self.assertTrue(account["id"] == recovered["id"])
        token = recovered["token"]
        active = post("sessions", {}, token)["sessions"]
        self.assertEqual(len(active), 2)
        post("logout", {"id": account["session"]}, token)
        post("sessions", {}, account["token"], 401)
        post("logout", {"id": "all"}, token)
        post("sessions", {}, token, 401)

    def test_address_declarations_attempts_and_replay(self):
        post("code", {"email": "invalid"}, expected=400)
        email = address()
        post("code", {"email": email})
        post("code", {"email": email}, expected=429)
        pin = mailbox(email)
        fields = {"email": email, "code": pin, "adult": False, "authority": True}
        post("login", fields, expected=400)
        fields["adult"] = True
        for _ in range(5):
            post("login", {**fields, "code": "invalid"}, expected=401)
        post("login", fields, expected=401)
        self.assertFalse(mailbox(email))
        email = address()
        post("code", {"email": email})
        fields.update(email=email, code=mailbox(email))
        post("login", fields)
        post("login", fields, expected=401)


def catalog_version(activity):
    path = ROOT / ".scratch/astra-server/catalog.json"
    if not path.exists():
        path = ROOT / "src/mobile/android/app/src/debug/assets/internal.json"
    entries = json.loads(path.read_text(encoding="utf-8"))["entries"]
    return next(row["version"] for row in entries if row["id"] == activity)


def event(activity=100, offset=0):
    now = datetime.now(timezone.utc) - timedelta(days=offset)
    return {"intent": secrets.token_hex(16), "activity": activity, "version": catalog_version(activity),
            "day": now.date().isoformat(), "recorded": now.isoformat(), "variation": False,
            "assessment": {"score": 4, "leading": 5, "participation": 2}}


def transfer(count=0):
    return {"intent": secrets.token_hex(16), "name": "Jardim", "confirmed": True,
            "child": {"name": "Lua", "phase": "6-11", "birth": "02/2026",
                      "events": [event(offset=i) for i in range(count)]}}


def issue(email):
    post("code", {"email": email})
    return mailbox(email)


class PrivacyTests(unittest.TestCase):
    def test_ap10_ap11_ap22_export_redaction_and_service_output(self):
        a, b = address(), address()
        owner, partner = login(a)["token"], login(b)["token"]
        source = transfer()
        marker = "Campo" + secrets.token_hex(5)
        source["child"]["name"] = marker
        receipt = post("create", source, owner)
        ref = dict(family=receipt["family"])
        child = receipt["child"]
        invite = post("invite", dict(ref, email=b, admin=False, children=[child]), owner)
        post("reply", dict(ref, invite=invite["id"], accept=True), partner)
        epoch = post("family", ref, partner)["epoch"]
        options = dict(support="expressions", minutes=47, reduced=True, routines=[], suspended=[100])
        post("options", dict(ref, child=child, epoch=epoch, revision=0, operation=secrets.token_hex(16),
                             value=dict(options, minutes=-1)), partner, 400)
        post("options", dict(ref, child=child, epoch=epoch, revision=0, operation=secrets.token_hex(16),
                             value=options), partner)
        practice = event()
        post("practice", dict(ref, children=[child], epoch=epoch, event=practice, separate=False), partner)
        personal_code = issue(b)
        post("export", dict(ref, code=personal_code), partner, 403)
        permit = post("export", dict(ref, code=issue(a)), owner)
        post("download", dict(id=permit["id"]), partner, 403)
        data = post("download", dict(id=permit["id"]), owner)
        fields = json.loads(data["structured"])
        self.assertEqual(fields["preferences"], [])
        row = fields["family"]["children"][0]["events"][0]
        self.assertEqual(row["assessment"]["score"], 4)
        self.assertEqual(row["assessment"]["participation"], 2)
        self.assertIsNone(row["assessment"].get("leading"))
        self.assertTrue(marker in data["report"] and "condução 5" not in data["report"])
        self.assertTrue(all(b not in output and "expressions" not in output for output in data.values()))
        own = post("export", dict(code=personal_code), partner)
        personal = json.loads(post("download", dict(id=own["id"]), partner)["structured"])
        self.assertIsNone(personal["family"])
        self.assertEqual(personal["ratings"][0]["assessment"]["leading"], 5)
        self.assertEqual(fields["ratings"], [])
        pid = next(m["id"] for m in post("family", ref, owner)["members"] if not m["mine"])
        post("revoke", dict(ref, member=pid), owner)
        removed = json.loads(post("download", dict(id=own["id"]), partner)["structured"])
        self.assertEqual(removed["ratings"], [])
        self.assertEqual(removed["preferences"], [])
        # AP-16 / AC-17. Departure preserves the practice but detaches the author.
        kept = post("family", ref, owner)["children"][0]["events"]
        self.assertEqual(len(kept), 1)
        self.assertIsNone(kept[0]["author"])
        self.assertEqual(kept[0]["assessment"]["score"], 4)
        self.assertIsNone(kept[0]["assessment"]["leading"])
        self.assertEqual(kept[0]["intent"], practice["intent"])
        self.assertEqual(personal["preferences"][0]["value"]["support"], "expressions")
        self.assertEqual(personal["preferences"][0]["value"]["minutes"], 47)
        for filename in ("astra-service.log", "astra-error.log"):
            log = (ROOT / ".scratch" / filename).read_bytes().replace(b"\\x00", b"")
            self.assertFalse(any(value.encode() in log for value in [a,b,marker,practice["intent"],source["child"]["birth"],'"leading"']))


    def test_export_scope_and_contact_change(self):
        old, new = address(), address()
        first, other = login(old)["token"], login(old)["token"]
        ref = {"family": post("create", transfer(3), first)["family"]}
        choice = dict(purpose="personalization", version=1, enabled=True)
        post("permission", choice, first)
        post("permission", choice, other)
        self.assertTrue(post("family", ref, other)["personalized"])
        post("permission", dict(choice, version=2), first, 400)
        post("permission", dict(choice, enabled=False), first)
        self.assertEqual(len(post("privacy", {}, first)["evidence"]), 2)
        self.assertFalse(post("family", ref, other)["personalized"])
        post("export", dict(ref, code=""), first, 400)
        code = issue(old)
        download = {"id": post("export", dict(ref, code=code), first)["id"]}
        post("export", dict(ref, code=code), first, 400)
        post("download", download, other, 403)
        data = post("download", download, first)
        self.assertIn("3 práticas", data["report"])
        fields = json.loads(data["structured"])
        self.assertEqual(len(fields["family"]["children"][0]["events"]), 3)
        self.assertTrue(first not in data["structured"] and "session" not in data["structured"])
        # AP-06. Remove just the rating. All practice and credit inputs survive.
        family = post("family", ref, first)
        child = family["children"][0]
        original = child["events"][0]
        change = dict(ref, child=child["id"], intent=original["intent"], revision=original["revision"],
                      epoch=family["epoch"], action="assess", assessment=None, operation=secrets.token_hex(16))
        post("change", change, first)
        post("change", change, first)
        events = post("family", ref, other)["children"][0]["events"]
        self.assertEqual(len(events), 3)
        self.assertEqual(events[0], dict(original, revision=original["revision"]+1, assessment=None))
        post("contact", dict(email=new, code=issue(old), newCode=issue(new)), first)
        post("privacy", {}, other, 401)
        post("download", download, first, 403)
        self.assertTrue(post("privacy", {}, first)["email"] == new)
        post("family", ref, login(old)["token"], 403)
        post("family", ref, login(new)["token"])


class GovernanceTests(unittest.TestCase):
    def test_concurrence_deletion_and_protected_review(self):
        a, b = address(), address()
        owner, partner = login(a)["token"], login(b)["token"]
        original = transfer(2)
        receipt = post("create", original, owner)
        ref = dict(family=receipt["family"])
        def govern(action, who=owner, expected=200, **extras):
            body = {} if action == "account" else dict(ref, revision=post("family", ref, who)["revision"])
            return post("govern", dict(body, code=issue(a if who == owner else b),
                                       action=action, confirmed=True, **extras), who, expected)
        govern("leave", expected=409)
        govern("account", expected=409)
        invite = post("invite", dict(ref, email=b, admin=False, children=[receipt["child"]]), owner)
        post("reply", dict(ref, invite=invite["id"], accept=True), partner)
        pid = next(m["id"] for m in post("family", ref, owner)["members"] if not m["mine"])
        govern("family", partner, 403)
        govern("promote", member=pid)
        permit = post("export", dict(ref, code=issue(a)), owner)
        self.assertEqual(govern("child", child=receipt["child"])["state"], "waiting")
        self.assertEqual(govern("child", child=receipt["child"])["state"], "waiting")
        self.assertEqual(len(post("family", ref, partner)["children"]), 1)
        govern("child", partner, child=receipt["child"])
        self.assertEqual(post("family", ref, owner)["children"], [])
        after = post("download", dict(id=permit["id"]), owner)
        self.assertEqual(json.loads(after["structured"])["family"]["children"], [])
        self.assertNotIn("Lua", after["report"])
        post("create", original, owner, 403)
        self.assertEqual(govern("family", partner)["state"], "waiting")
        govern("family")
        post("family", ref, partner, 403)
        post("family", ref, owner, 403)
        govern("account", partner)
        post("privacy", {}, partner, 401)
        ref = dict(family=post("create", transfer(1), owner)["family"])
        self.assertEqual(govern("dispute")["state"], "held")
        self.assertEqual(post("family", ref, owner)["review"], "received")
        govern("family", expected=409)
        post("add", dict(ref, intent=secrets.token_hex(16), confirmed=True,
                         child=transfer()["child"]), owner, 409)


class IncorporationTests(unittest.TestCase):
    def test_review_without_automatic_merge(self):
        who = address()
        owner, caregiver = login(address())["token"], login(who)["token"]
        ids = post("create", transfer(1), owner)
        ref = dict(family=ids["family"])
        invite = post("invite", dict(ref, email=who, children=[ids["child"]], admin=False), owner)
        post("reply", dict(ref, invite=invite["id"], accept=True), caregiver)
        visible = post("family", ref, caregiver)
        events = [event(),event(101)]
        request = dict(ids, epoch=visible["epoch"], confirmed=True, operation=secrets.token_hex(16), events=events)
        post("propose", dict(request, confirmed=False), caregiver, 403)
        post("propose", request, caregiver)
        post("propose", request, caregiver)
        before = post("family", ref, owner)
        self.assertEqual(len(before["children"][0]["events"]), 1)
        pending, = before["requests"]
        self.assertTrue(pending["events"][0]["possible"])
        self.assertNotIn("assessment", pending["events"][1])
        review = dict(ids, request=pending["id"], confirmed=True, operation=secrets.token_hex(16),
                      revision=before["revision"], epoch=before["epoch"], include=[events[1]["intent"]])
        post("decide", dict(review, epoch=visible["epoch"]), caregiver, 403)
        post("decide", dict(review, revision=0), owner, 409)
        post("decide", review, owner)
        post("decide", review, owner)
        after = post("family", ref, owner)
        self.assertEqual(len(after["children"][0]["events"]), 2)
        self.assertIsNone(after["children"][0]["events"][1]["assessment"]["leading"])
        self.assertEqual(after["requests"], [])
        self.assertTrue(post("family", ref, caregiver)["children"][0]["events"][1]["mine"])


class SharingTests(unittest.TestCase):
    def test_transfer_selective_access_sync_conflicts_and_revocation(self):
        email = address()
        owner, carer, stranger = [login(e)["token"] for e in (address(), email, address())]
        request = transfer(10)
        settings = dict(support="direct", minutes=15, reduced=False, routines=[], suspended=[101])
        request["child"]["options"] = settings
        post("create", {**request, "confirmed": False}, owner, 400)
        result = post("create", request, owner)
        self.assertEqual(result, post("create", request, owner))
        post("create", {**request, "name": "Outro"}, owner, 409)
        ref = {"family": result["family"]}
        first = result["child"]
        add = {**ref, "child": transfer()["child"], "confirmed": True, "intent": secrets.token_hex(16)}
        second = post("add", add, owner)["child"]
        self.assertNotEqual(first, second)
        before = post("family", ref, owner)
        self.assertEqual([len(c["events"]) for c in before["children"]], [10, 0])
        post("family", ref, carer, 403)
        invite = {**ref, "email": email, "admin": False, "children": [first]}
        def send():
            return {**ref, "invite": post("invite", invite, owner)["id"], "accept": True}
        cancelled = send()
        post("cancel", cancelled, owner)
        post("reply", cancelled, carer, 403)
        old, good = send(), send()
        post("reply", old, carer, 403)
        post("reply", good, stranger, 403)
        post("reply", good, carer)
        post("reply", good, carer, 403)
        visible = post("family", ref, carer)
        self.assertEqual([c["id"] for c in visible["children"]], [first])
        access = next(n for n in post("notices", {}, carer)["items"] if n["kind"] == "access")
        self.assertEqual(set(access), {"kind","id","read","created"})
        self.assertFalse(access["read"])
        opened = {"id": access["id"]}
        post("notice", opened, owner, 403)
        self.assertEqual(post("notice", opened, carer)["family"], ref["family"])
        self.assertTrue(next(n for n in post("notices", {}, carer)["items"] if n["id"] == access["id"])["read"])
        self.assertIsNone(visible["children"][0]["birth"])
        self.assertIsNone(visible["children"][0]["options"])
        pref = dict(ref, child=first, epoch=visible["epoch"], revision=0,
                    operation=secrets.token_hex(16), value=dict(settings, support="steps"))
        post("options", dict(pref, child=second), carer, 403)
        post("options", dict(pref, value=dict(settings, routines=["invalid"])), carer, 400)
        post("options", pref, carer)
        post("options", pref, carer)
        post("options", dict(pref, operation=secrets.token_hex(16)), carer, 409)
        self.assertEqual(post("family", ref, carer)["children"][0]["options"]["support"], "steps")
        self.assertEqual(post("family", ref, owner)["children"][0]["options"]["support"], "direct")
        profile = dict(ref, epoch=before["epoch"], child=first, revision=1, name="Lua", phase="12-23",
                       operation=secrets.token_hex(16))
        home = dict(ref, epoch=before["epoch"], revision=0, child=first, noMaterials=True, operation=secrets.token_hex(16))
        post("materials", dict(home, epoch=visible["epoch"]), carer, 403)
        post("materials", home, owner)
        post("materials", home, owner)
        post("materials", dict(home, operation=secrets.token_hex(16)), owner, 409)
        self.assertTrue(post("family", ref, carer)["noMaterials"])
        post("profile", dict(profile, routines=["bad"]), owner, 400)
        profile["routines"] = ["Ao acordar"]
        post("profile", dict(profile, epoch=visible["epoch"]), carer, 403)
        post("profile", profile, owner)
        post("profile", profile, owner)
        post("profile", dict(profile, name="Sol"), owner, 409)
        self.assertEqual(post("family", ref, carer)["children"][0]["routines"], ["Ao acordar"])
        self.assertIsNone(post("family", ref, owner)["children"][1]["routines"])
        today = datetime.now(timezone.utc).date()
        target = dict(ref, epoch=before["epoch"], child=first, revision=2, days=5,
                      week=(today - timedelta(days=today.weekday())).isoformat(), operation=secrets.token_hex(16))
        post("target", dict(target, epoch=visible["epoch"]), carer, 403)
        post("target", dict(target, days=9), owner, 400)
        post("target", target, owner)
        post("target", target, owner)
        post("target", dict(target, operation=secrets.token_hex(16)), owner, 409)
        updated_child = post("family", ref, carer)["children"][0]
        self.assertEqual(updated_child["revision"], 3)
        self.assertEqual(updated_child["goals"][0]["days"], 5)
        record = visible["children"][0]["events"][0]
        self.assertIsNone(record["assessment"]["leading"])
        self.assertEqual(record["assessment"]["score"], 4)
        post("export", dict(ref, code=""), carer, 403)
        post("add", add, carer, 403)
        post("invite", invite, carer, 403)
        reminder = dict(enabled=True, minute=450, mask=127, offset=-180, targets=[dict(ref, child=second)])
        post("schedule", reminder, carer, 403)
        reminder["targets"] = [dict(ref, child=first)]
        post("schedule", reminder, carer)
        self.assertTrue(post("reminders", dict(offset=-180), carer)["profiles"][0]["selected"])
        self.assertFalse(post("reminders", dict(offset=-180), owner)["enabled"])
        pending = {**ref, "epoch": visible["epoch"], "children": [first], "event": event()}
        post("practice", {**pending, "children": [first, second]}, carer, 403)
        post("practice", pending, carer, 409)
        pending["separate"] = True
        post("practice", pending, carer)
        post("practice", pending, carer)
        updated = post("family", ref, owner)
        self.assertEqual(len(updated["children"][0]["events"]), 11)
        edit = {**ref, "child": first, "intent": record["intent"], "epoch": visible["epoch"], "revision": 1, "action": "delete"}
        post("change", edit, carer, 403)
        edit.update(intent=pending["event"]["intent"], action="date", day=event(offset=3)["day"])
        post("change", edit, carer)
        post("change", edit, carer, 409)
        post("change", {**edit, "epoch": before["epoch"], "action": "assess","revision":2}, owner, 403)
        post("change", {**edit, "action":"delete","revision":2}, carer)
        post("practice", pending, carer, 409)
        joint = {**pending, "event": event(), "children": [first, second], "epoch": before["epoch"]}
        post("practice", joint, owner)
        post("practice", joint, owner)
        self.assertEqual([len(c["events"]) for c in post("family", ref, owner)["children"]], [11, 1])
        other = post("create", transfer(), stranger)
        post("family", {"family":other["family"]}, owner, 403)
        post("practice", {**joint,"children":[other["child"]]}, owner, 403)
        member = next(m["id"] for m in updated["members"] if not m["mine"])
        post("revoke", {**ref, "member":member}, owner)
        post("family", ref, carer, 403)
        post("practice", {**pending, "event":event()}, carer, 403)
        post("notice", opened, carer, 403)
        self.assertFalse(any(n["kind"]=="access" for n in post("notices", {}, carer)["items"]))
        post("reply",send(),carer)
        post("notice", opened, carer, 403)
        post("practice", {**pending, "event":event()},carer,403)
        self.assertEqual(len(post("list", {}, owner)["families"]),1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
