"""Two-client test channel. No platform billing credentials or chargeable transactions."""
import concurrent.futures
import http.client
import json
import secrets
import unittest

from check import address, catalog_version, event, issue, login, post, transfer


class BillingTests(unittest.TestCase):
    def setUp(self):
        self.email = address()
        self.payer = login(self.email)["token"]
        self.second = login(self.email)["token"]
        self.first = post("create", transfer(), self.payer)
        self.ref = {"family": self.first["family"]}
        self.other = {"family": post("create", transfer(), self.payer)["family"]}
        self.price = post("plan", self.ref, self.payer)["cents"]

    def invite(self, admin=False):
        email = address()
        invited = login(email)["token"]
        invitation = post("invite", dict(self.ref, children=[self.first["child"]],
                                          email=email, admin=admin), self.payer)
        post("reply", dict(self.ref, invite=invitation["id"], accept=True), invited)
        return invited

    def request(self, scenario="pending"):
        return dict(self.ref, intent=secrets.token_hex(16), cents=self.price, confirmed=True, scenario=scenario)

    def status(self):
        return post("plan", self.ref, self.payer)

    def control(self, action, actor=None, expected=200, snapshot=None):
        state = snapshot or self.status()
        return post("simulate", dict(order=state["order"], sequence=state["sequence"], action=action),
                    actor or self.payer, expected)

    def test_lost_reply_restore_access_and_expiry(self):
        carer = self.invite()
        admin = self.invite(True)
        post("buy", self.request(), carer, 403)
        self.assertTrue(self.status()["canBuy"])
        instruction = dict(self.ref, activity=104, version=catalog_version(104))
        post("instruction", instruction, self.payer, 403)
        start = self.request("lost")
        with self.assertRaises((http.client.RemoteDisconnected, ConnectionResetError)):
            post("buy", start, self.payer)
        recovered = post("restore", self.ref, self.second)
        self.assertTrue(recovered["active"])
        def billing_notices(actor):
            return [n for n in post("notices", {}, actor)["items"] if n["kind"]=="billing"]
        self.assertEqual(len(billing_notices(self.second)),1)
        self.assertEqual(billing_notices(carer),[])
        self.assertEqual(billing_notices(admin),[])
        post("buy", self.request(), admin, 409)
        self.assertEqual(len(post("payments", {}, self.second)["payments"]), 1)
        post("instruction", instruction, carer)
        post("instruction", dict(instruction, **self.other), self.payer, 403)
        self.assertFalse(post("plan", self.other, self.payer)["active"])
        self.control("cancel", admin, 403)
        self.control("cancel", carer, 403)
        family = post("family", self.ref, carer)
        self.assertTrue(family["plan"]["active"])
        self.assertIsNone(family["plan"]["order"])
        practice = dict(self.ref, epoch=family["epoch"], children=[self.first["child"]], event=event(104))
        post("practice", practice, carer)
        self.control("renew")
        self.assertGreater(self.status()["until"], recovered["until"])
        self.control("replay", snapshot=recovered)
        self.assertEqual(self.status()["sequence"], 3)
        self.control("cancel", self.second)
        self.assertTrue(self.status()["active"])
        self.assertFalse(self.status()["renewable"])
        post("instruction", instruction, carer)
        self.control("expire")
        post("instruction", instruction, carer, 403)
        post("practice", dict(practice, event=event(104)), carer, 403)
        post("practice", dict(practice, event=event()), carer)
        self.assertEqual(len(post("family", self.ref, carer)["children"][0]["events"]), 2)
        # AP-21. Losing the entitlement does not gate privacy or the original history.
        setting = dict(purpose="personalization", version=1, enabled=False)
        post("permission", setting, self.second)
        self.assertFalse(post("privacy", {}, self.payer)["evidence"][-1]["enabled"])
        permit = post("export", dict(self.ref, code=issue(self.email)), self.payer)
        data = post("download", dict(id=permit["id"]), self.payer)
        exported = json.loads(data["structured"])["family"]["children"][0]["events"]
        self.assertCountEqual([row["activity"] for row in exported], [100,104])
        self.assertTrue(all(row["assessment"]["leading"] is None for row in exported))
        self.assertTrue(self.status()["canBuy"])

    def test_unknown_concurrent_retry_reordered_and_refund(self):
        start = self.request("unknown")
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            results = list(pool.map(lambda t: post("buy", start, t), [self.payer, self.second]))
        self.assertTrue(results[0]["order"] == results[1]["order"])
        self.assertFalse(self.status()["canBuy"])
        post("buy", self.request(), self.second, 409)
        self.control("fail")
        self.assertTrue(self.status()["canBuy"])
        pending = post("buy", self.request(), self.second)
        self.assertEqual(len(post("payments", {}, self.second)["payments"]), 2)
        self.assertFalse(pending["active"])
        self.control("approve")
        self.control("approve", expected=409, snapshot=pending)
        self.control("decline")
        self.assertTrue(self.status()["active"])
        self.control("refund")
        self.control("replay", snapshot=pending)
        self.assertFalse(self.status()["active"])
        self.assertEqual(self.status()["state"], "refunded")
        post("buy", start, self.second, 409)

    def test_payer_exit_preserves_period_and_separates_billing(self):
        admin = self.invite(True)
        post("buy", self.request(), self.payer)
        self.control("approve")
        plan = self.status()
        family = post("family", self.ref, self.payer)
        post("govern", dict(self.ref, revision=family["revision"], confirmed=True,
                            action="leave", code=issue(self.email)), self.payer)
        post("family", self.ref, self.second, 403)
        payment, = post("payments", {}, self.second)["payments"]
        self.assertFalse(payment["renew"])
        self.assertFalse("family" in payment)
        self.assertTrue(post("plan", self.ref, admin)["active"])
        self.assertTrue(payment["order"] == plan["order"])
        self.control("expire", snapshot=payment)
        self.assertTrue(post("plan", self.ref, admin)["canBuy"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
