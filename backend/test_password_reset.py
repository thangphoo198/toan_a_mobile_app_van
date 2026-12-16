import os
import sqlite3
import tempfile
import unittest
from contextlib import contextmanager
from unittest.mock import patch

from fastapi import FastAPI
from fastapi.testclient import TestClient
from password_reset import install


class PasswordResetTests(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.TemporaryDirectory()

        @contextmanager
        def db():
            conn = sqlite3.connect(self.root.name + "/test.db")
            conn.row_factory = sqlite3.Row
            try:
                yield conn
                conn.commit()
            finally:
                conn.close()

        self.db = db
        with db() as conn:
            conn.executescript("""
                CREATE TABLE users(id INTEGER,password_hash TEXT,email TEXT,
                    username TEXT,phone TEXT,product TEXT);
                CREATE TABLE sessions(user_id INTEGER,revoked INTEGER);
                INSERT INTO users VALUES(1,'oldhash','owner@example.com','owner','0912345678','van');
                INSERT INTO users VALUES(2,'otherhash','other@example.com','owner','0999999999','xiaozhi');
                INSERT INTO sessions VALUES(1,0);
                INSERT INTO sessions VALUES(2,0);
            """)
        app = FastAPI()
        install(app, db, lambda p: "hashed:" + p, "test-only-secret")
        self.client = TestClient(app)
        self.env = patch.dict(os.environ, {
            "OTP_SMTP_HOST": "smtp.example.com", "OTP_SMTP_USER": "test",
            "OTP_SMTP_PASSWORD": "test", "OTP_MAIL_FROM": "test@example.com",
        })
        self.env.start()
        self.sender = patch("password_reset.send_code")
        self.send = self.sender.start()
        self.random = patch("password_reset.secrets.randbelow", return_value=123456)
        self.random.start()

    def tearDown(self):
        self.random.stop()
        self.sender.stop()
        self.env.stop()
        self.root.cleanup()

    def begin(self, identifier="owner", email="owner@example.com"):
        return self.client.post("/api/auth/forgot-password", json={"identifier": identifier, "email": email})

    def confirm(self, challenge, code="123456", password="newpassword"):
        return self.client.post("/api/auth/reset-password", json={
            "challenge": challenge, "code": code, "new_password": password,
        })

    def test_success_replay_and_namespace_isolation(self):
        response = self.begin()
        self.assertEqual(response.status_code, 200)
        self.assertNotIn("123456", response.text)
        self.send.assert_called_once_with("owner@example.com", "123456")
        key = response.json()["challenge"]
        self.assertEqual(self.confirm(key).status_code, 200)
        self.assertEqual(self.confirm(key).status_code, 400)
        with self.db() as db:
            self.assertEqual(db.execute("SELECT password_hash FROM users WHERE id=1").fetchone()[0], "hashed:newpassword")
            self.assertEqual(db.execute("SELECT password_hash FROM users WHERE id=2").fetchone()[0], "otherhash")
            self.assertEqual(db.execute("SELECT revoked FROM sessions WHERE user_id=1").fetchone()[0], 1)
            self.assertEqual(db.execute("SELECT revoked FROM sessions WHERE user_id=2").fetchone()[0], 0)

    def test_unknown_or_wrong_email_returns_generic_challenge_without_mail(self):
        for identifier, email in [("missing", "owner@example.com"), ("owner", "other@example.com")]:
            response = self.begin(identifier, email)
            self.assertEqual(response.status_code, 200)
            self.assertEqual(set(response.json()), {"challenge", "expires_in", "resend_after"})
            self.assertEqual(self.confirm(response.json()["challenge"]).status_code, 400)
        self.send.assert_not_called()

    def test_five_wrong_attempts_lock_challenge(self):
        key = self.begin().json()["challenge"]
        for _ in range(5):
            self.assertEqual(self.confirm(key, "000000").status_code, 400)
        self.assertEqual(self.confirm(key).status_code, 400)
        with self.db() as db:
            self.assertEqual(db.execute("SELECT attempts FROM valve_password_resets").fetchone()[0], 5)
            self.assertEqual(db.execute("SELECT password_hash FROM users WHERE id=1").fetchone()[0], "oldhash")

    def test_resend_limits_and_old_challenge_revocation(self):
        key = self.begin().json()["challenge"]
        self.assertEqual(self.begin().status_code, 429)
        # Phone-number alias must share the account's cooldown.
        self.assertEqual(self.begin("0912345678").status_code, 429)
        with self.db() as db:
            db.execute("UPDATE valve_password_resets SET created=created-61")
        new_key = self.begin().json()["challenge"]
        self.assertEqual(self.confirm(key).status_code, 400)
        self.assertEqual(self.confirm(new_key).status_code, 200)

    def test_expiry_and_account_changes(self):
        key = self.begin().json()["challenge"]
        with self.db() as db:
            db.execute("UPDATE valve_password_resets SET expires=0")
        self.assertEqual(self.confirm(key).status_code, 400)
        with self.db() as db:
            db.execute("UPDATE valve_password_resets SET expires=9999999999")
            db.execute("UPDATE users SET email='changed@example.com' WHERE id=1")
        self.assertEqual(self.confirm(key).status_code, 400)

    def test_missing_mail_config_and_delivery_failure(self):
        with patch.dict(os.environ, {"OTP_SMTP_HOST": ""}):
            self.assertEqual(self.begin().status_code, 503)
        self.send.side_effect = OSError("delivery failed")
        self.assertEqual(self.begin().status_code, 503)
        with self.db() as db:
            self.assertEqual(db.execute("SELECT expires FROM valve_password_resets").fetchone()[0], 0)

    def test_password_and_code_validation(self):
        key = self.begin().json()["challenge"]
        self.assertEqual(self.confirm(key, password="short").status_code, 422)
        self.assertEqual(self.confirm(key, code="123").status_code, 422)


if __name__ == "__main__":
    unittest.main()
