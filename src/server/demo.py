"""Provision a disposable family through the same loopback API as Android."""
import secrets

from check import login, post, transfer


def main():
    suffix = secrets.token_hex(4)
    admin = f"sol{suffix}@example.test"
    guest = f"mar{suffix}@example.test"
    account = login(admin)
    token = account["token"]
    try:
        source = transfer(10)
        source["child"].pop("birth")
        receipt = post("create", source, token)
        ref = dict(family=receipt["family"])
        second = dict(name="Estrela", phase="6-11", events=[])
        post("add", dict(ref, child=second, confirmed=True, intent=secrets.token_hex(16)), token)
        post("invite", dict(ref, email=guest, admin=False, children=[receipt["child"]]), token)
        children = post("family", ref, token)["children"]
        if sorted(len(child["events"]) for child in children) != [0, 10]:
            raise RuntimeError("Unexpected family history")
    finally:
        post("logout", {"id": account["session"]}, token)
    print(f"Admin: {admin}\nInvite (Lua only): {guest}")


if __name__ == "__main__":
    main()
