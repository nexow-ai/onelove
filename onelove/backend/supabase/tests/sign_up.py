# /// script
# requires-python = ">=3.12"
# dependencies = ["psycopg[binary]>=3.2"]
# ///
"""Can a real person sign up through the API, and can nobody else get into their account?

Run with `make test-sign-up`. Reads the codes from the local test inbox. Removes its users again.
"""

import json
import os
import re
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from pathlib import Path

import psycopg

ENV = json.loads((Path(__file__).parents[3] / "apps/onelove/env/dev.json").read_text())
API, KEY = ENV["SUPABASE_URL"], ENV["SUPABASE_PUBLISHABLE_KEY"]
INBOX = os.environ.get("INBOX_URL", "http://127.0.0.1:55324")
DB = os.environ.get("DB_URL", "postgresql://postgres:postgres@127.0.0.1:55322/postgres")
DOMAIN = "sign-up.example.test"


def call(url, body=None, token=None):
    """POST when there is a body, GET otherwise. Returns (status, answer)."""
    request = urllib.request.Request(url, headers={"apikey": KEY, "Content-Type": "application/json"})
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    data = None if body is None else json.dumps(body).encode()
    try:
        with urllib.request.urlopen(request, data, timeout=10) as answer:
            return answer.status, json.load(answer)
    except urllib.error.HTTPError as error:
        return error.code, json.load(error)


def new_email():
    return f"{uuid.uuid4().hex}@{DOMAIN}"


def ask_for_code(email):
    status, answer = call(f"{API}/auth/v1/otp", {"email": email, "create_user": True})
    assert status == 200, answer
    return answer


def read_mail(email):
    """The newest email to this address, as text."""
    query = urllib.parse.quote(f'to:"{email}"')
    for _ in range(50):
        messages = call(f"{INBOX}/api/v1/search?query={query}")[1]["messages"]
        if messages:
            return call(f"{INBOX}/api/v1/message/{messages[0]['ID']}")[1]["HTML"]
        time.sleep(0.1)
    raise AssertionError(f"no email for {email}")


def sign_in(email):
    """Asks for a code, reads it from the inbox and returns the access token."""
    ask_for_code(email)
    mail = read_mail(email)
    assert "http" not in mail, f"the email should have a code and no links:\n{mail}"
    status, session = verify(email, re.search(r"\b\d{6}\b", mail).group())
    assert status == 200, session
    return session["access_token"]


def verify(email, code):
    return call(f"{API}/auth/v1/verify", {"type": "email", "email": email, "token": code})


def rpc(token, function, **params):
    status, answer = call(f"{API}/rest/v1/rpc/{function}", params, token)
    assert status == 200, answer
    return answer


def minute_passes(db, email):
    """Codes can be asked for once a minute. Pretend it went by."""
    db.execute(
        "update auth.users set confirmation_sent_at = confirmation_sent_at - interval '2 minutes',"
        " recovery_sent_at = recovery_sent_at - interval '2 minutes' where email = %s",
        (email,),
    )


def a_new_person_signs_up(db):
    email = new_email()
    token = sign_in(email)
    assert rpc(token, "get_onboarding_step") == "birthdate"
    assert rpc(token, "set_birthdate", birthdate="1995-05-04") == "terms"
    # Signed out, as in the app: the texts are public.
    texts = call(f"{API}/rest/v1/legal_texts?language=eq.en&order=published_at.desc")[1]
    for kind in ("terms", "privacy", "biometric_matching"):
        text = next(text for text in texts if text["kind"] == kind)
        step = rpc(token, "set_consent", kind=kind, version=text["version"], language="en", granted=True)
    assert step == "recording", step
    stored = call(f"{API}/rest/v1/consents?select=kind,version,granted&order=id", token=token)[1]
    assert [row["kind"] for row in stored] == ["terms", "privacy", "biometric_matching"], stored
    assert all(row["version"] and row["granted"] for row in stored), stored
    assert rpc(token, "get_feed") == [], "nobody watches before going live"

    minute_passes(db, email)
    assert ask_for_code(email) == ask_for_code(new_email()), "the answer tells who has an account"
    minute_passes(db, email)
    token = sign_in(email)  # someone coming back gets another template: also a code, no link
    assert rpc(token, "get_onboarding_step") == "recording", "they continue where they stopped"


def a_wrong_code_does_not_work(db):
    email = new_email()
    ask_for_code(email)
    right = re.search(r"\b\d{6}\b", read_mail(email)).group()
    status, _ = verify(email, "000000" if right != "000000" else "111111")
    assert status == 403, status


def a_minor_stays_out(db):
    token = sign_in(new_email())
    assert rpc(token, "set_birthdate", birthdate=f"{time.localtime().tm_year - 15}-01-01") == "too_young"
    assert rpc(token, "set_birthdate", birthdate="1995-05-04") == "too_young"


def a_stranger_cannot_prepare_an_account(db):
    """Someone registers another person's address with a password, then waits for them to join."""
    victim, password = new_email(), "chosen-by-the-stranger"
    call(f"{API}/auth/v1/signup", {"email": victim, "password": password})
    sneak_in = {"email": victim, "password": password}
    assert call(f"{API}/auth/v1/token?grant_type=password", sneak_in)[0] == 400, "signed in without confirming"

    minute_passes(db, victim)
    sign_in(victim)
    status, answer = call(f"{API}/auth/v1/token?grant_type=password", sneak_in)
    assert status == 400, "the stranger's password opens the account"
    assert answer["error_code"] == "invalid_credentials", answer


if __name__ == "__main__":
    with psycopg.connect(DB, autocommit=True) as db:
        try:
            for scenario in (
                a_new_person_signs_up,
                a_wrong_code_does_not_work,
                a_minor_stays_out,
                a_stranger_cannot_prepare_an_account,
            ):
                scenario(db)
                print("ok  ", scenario.__name__.replace("_", " "))
        finally:
            db.execute("delete from auth.users where email like %s", (f"%{DOMAIN}",))
