"""Public, email-verified password recovery for valve accounts only.

Install after the existing backend's routes:
    from password_reset import install as install_password_reset
    install_password_reset(app, get_db, hash_password, SECRET_KEY)
"""
import hashlib
import hmac
import ipaddress
import os
import re
import secrets
import smtplib
import ssl
import time
from email.message import EmailMessage

from fastapi import HTTPException, Request
from pydantic import BaseModel, Field

INVALID = "Mã OTP không đúng, đã hết hạn hoặc đã dùng. Vui lòng yêu cầu mã mới."
RATE_LIMITED = "Vui lòng chờ 60 giây; tối đa 5 yêu cầu mỗi giờ."
MAIL_UNAVAILABLE = "Chưa gửi được email. Vui lòng thử lại sau."


class Begin(BaseModel):
    identifier: str = Field(min_length=1, max_length=128)
    email: str = Field(min_length=3, max_length=254)


class Confirm(BaseModel):
    challenge: str = Field(pattern=r"^[a-f0-9]{32}$")
    code: str = Field(pattern=r"^[0-9]{6}$")
    new_password: str = Field(min_length=8, max_length=128)


def send_code(email, code):
    msg = EmailMessage()
    msg["From"] = os.environ["OTP_MAIL_FROM"]
    msg["To"] = email
    msg["Subject"] = "AQUATECHVINA – Mã khôi phục mật khẩu"
    msg.set_content(
        f"Mã OTP đặt lại mật khẩu: {code}\n"
        "Mã có hiệu lực 10 phút và chỉ dùng một lần. Không chia sẻ mã này.\n"
        "Nếu bạn không yêu cầu đặt lại mật khẩu, hãy bỏ qua email này."
    )
    implicit = os.getenv("OTP_SMTP_SSL", "false").lower() == "true"
    port = int(os.getenv("OTP_SMTP_PORT", "465" if implicit else "587"))
    options = {"timeout": 15}
    if implicit:
        options["context"] = ssl.create_default_context()
    factory = smtplib.SMTP_SSL if implicit else smtplib.SMTP
    with factory(os.environ["OTP_SMTP_HOST"], port, **options) as smtp:
        if not implicit:
            smtp.starttls(context=ssl.create_default_context())
        smtp.login(os.environ["OTP_SMTP_USER"], os.environ["OTP_SMTP_PASSWORD"])
        smtp.send_message(msg)


def install(app, get_db, hash_password, secret):
    # Separate storage avoids collisions with authenticated XiaoZhi password OTPs.
    with get_db() as db:
        db.execute("""CREATE TABLE IF NOT EXISTS valve_password_resets (
            id TEXT PRIMARY KEY, user_id INTEGER, digest TEXT NOT NULL,
            password_hash TEXT, email TEXT, account_key TEXT NOT NULL,
            ip_key TEXT NOT NULL, expires REAL NOT NULL,
            attempts INTEGER NOT NULL DEFAULT 0, created REAL NOT NULL)""")
        db.execute("CREATE INDEX IF NOT EXISTS idx_valve_resets_account ON valve_password_resets(account_key,created)")
        db.execute("CREATE INDEX IF NOT EXISTS idx_valve_resets_ip ON valve_password_resets(ip_key,created)")

    def digest(value):
        return hmac.new(secret.encode(), value.encode(), hashlib.sha256).hexdigest()

    def begin(body: Begin, request: Request):
        identifier = body.identifier.strip()
        email = body.email.strip()
        if not identifier or not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", email):
            raise HTTPException(400, "Vui lòng nhập email hợp lệ.")
        if not all(os.getenv(k) for k in (
            "OTP_SMTP_HOST", "OTP_SMTP_USER", "OTP_SMTP_PASSWORD", "OTP_MAIL_FROM"
        )):
            raise HTTPException(503, MAIL_UNAVAILABLE)
        ip = request.client.host if request.client else "unknown"
        # Nginx replaces X-Real-IP. Accept it only from the local reverse proxy.
        if ip in ("127.0.0.1", "::1"):
            try:
                ip = str(ipaddress.ip_address(request.headers.get("x-real-ip", ip)))
            except ValueError:
                pass
        account_key = digest("account:" + identifier.lower())
        ip_key = digest("ip:" + ip)
        challenge = secrets.token_hex(16)
        code = f"{secrets.randbelow(1000000):06d}"
        now = time.time()
        with get_db() as db:
            db.execute("BEGIN IMMEDIATE")
            db.execute("DELETE FROM valve_password_resets WHERE created<?", (now - 86400,))
            count, latest = db.execute(
                "SELECT COUNT(*),MAX(created) FROM valve_password_resets WHERE account_key=? AND created>?",
                (account_key, now - 3600),
            ).fetchone()
            ip_count = db.execute(
                "SELECT COUNT(*) FROM valve_password_resets WHERE ip_key=? AND created>?",
                (ip_key, now - 3600),
            ).fetchone()[0]
            if count >= 5 or (latest is not None and now - latest < 60) or ip_count >= 30:
                raise HTTPException(429, RATE_LIMITED)
            users = db.execute(
                "SELECT id,password_hash,email FROM users WHERE product='van' AND (username=? OR phone=?) AND lower(trim(email))=?",
                (identifier, identifier, email.lower()),
            ).fetchall()
            user = users[0] if len(users) == 1 else None
            if user:
                # Also rate limit by actual identity so aliases cannot bypass it.
                user_count, user_latest = db.execute(
                    "SELECT COUNT(*),MAX(created) FROM valve_password_resets WHERE user_id=? AND created>?",
                    (user["id"], now - 3600),
                ).fetchone()
                if user_count >= 5 or (user_latest is not None and now - user_latest < 60):
                    raise HTTPException(429, RATE_LIMITED)
                db.execute("UPDATE valve_password_resets SET expires=0 WHERE user_id=?", (user["id"],))
            db.execute(
                "INSERT INTO valve_password_resets VALUES(?,?,?,?,?,?,?,?,0,?)",
                (challenge, user["id"] if user else None,
                 digest(challenge + ":" + code),
                 user["password_hash"] if user else None,
                 user["email"].strip() if user else None,
                 account_key, ip_key, now + 600, now),
            )
        if user:
            try:
                # Destination comes only from the account, never arbitrary input.
                send_code(user["email"].strip(), code)
            except (OSError, smtplib.SMTPException, ValueError):
                with get_db() as db:
                    db.execute("UPDATE valve_password_resets SET expires=0 WHERE id=?", (challenge,))
                raise HTTPException(503, MAIL_UNAVAILABLE) from None
        # Same response for matching and unknown accounts; never disclose OTP/email.
        return {"challenge": challenge, "expires_in": 600, "resend_after": 60}

    def confirm(body: Confirm):
        error = False
        # Password hashing is intentionally outside the SQLite write transaction.
        with get_db() as db:
            row = db.execute("SELECT * FROM valve_password_resets WHERE id=?", (body.challenge,)).fetchone()
        valid = (row and row["user_id"] is not None and row["expires"] > time.time()
                 and row["attempts"] < 5
                 and hmac.compare_digest(row["digest"], digest(body.challenge + ":" + body.code)))
        new_hash = hash_password(body.new_password) if valid else None
        with get_db() as db:
            db.execute("BEGIN IMMEDIATE")
            row = db.execute("SELECT * FROM valve_password_resets WHERE id=?", (body.challenge,)).fetchone()
            if not row or row["expires"] <= time.time() or row["attempts"] >= 5:
                error = True
            elif row["user_id"] is None or not hmac.compare_digest(row["digest"], digest(body.challenge + ":" + body.code)):
                db.execute("UPDATE valve_password_resets SET attempts=attempts+1 WHERE id=?", (body.challenge,))
                error = True
            elif new_hash is None:
                error = True
            else:
                user = db.execute("SELECT password_hash,email FROM users WHERE id=? AND product='van'", (row["user_id"],)).fetchone()
                if not user or user["password_hash"] != row["password_hash"] or (user["email"] or "").strip() != row["email"]:
                    error = True
                else:
                    db.execute("UPDATE users SET password_hash=? WHERE id=?", (new_hash, row["user_id"]))
                    db.execute("UPDATE sessions SET revoked=1 WHERE user_id=?", (row["user_id"],))
                    db.execute("UPDATE valve_password_resets SET expires=0 WHERE user_id=?", (row["user_id"],))
        # Raise after commit so failed attempts remain counted.
        if error:
            raise HTTPException(400, INVALID)
        return {"ok": True}

    app.add_api_route("/api/auth/forgot-password", begin, methods=["POST"])
    app.add_api_route("/api/auth/reset-password", confirm, methods=["POST"])
