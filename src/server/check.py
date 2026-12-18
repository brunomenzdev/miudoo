"""Live synthetic checks. Never print addresses, codes, tokens or responses."""
import json
import secrets
import ssl
import subprocess
import unittest
import urllib.error
import urllib.request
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


if __name__ == "__main__":
    unittest.main(verbosity=2)
