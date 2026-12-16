# Valve password recovery

`password_reset.py` extends the existing FastAPI valve backend. It uses the
existing `users` and `sessions` tables and PBKDF2 password hashing function.
It supports the valve account namespace (`product='van'`) only.

Copy the module next to the deployed `app.py`, then add after its existing routes:

```python
from password_reset import install as install_password_reset
install_password_reset(app, get_db, hash_password, SECRET_KEY)
```

The existing backend process must provide `OTP_SMTP_HOST`, `OTP_SMTP_USER`,
`OTP_SMTP_PASSWORD`, and `OTP_MAIL_FROM`. Optional settings: `OTP_SMTP_PORT`
(587 by default) and `OTP_SMTP_SSL` (`true` for implicit TLS, otherwise STARTTLS).
Do not put credentials in source control.

Endpoints:

- `POST /api/auth/forgot-password`: `identifier` (username or phone) and `email`
  (registered email). Returns `challenge`, `expires_in: 600`, `resend_after: 60`.
  Unknown accounts get the same response and no email.
- `POST /api/auth/reset-password`: `challenge`, six-digit `code`, `new_password`
  (8–128 characters). Returns `ok: true` after committing the change and
  revoking all sessions and outstanding reset challenges for that identity.

The module limits requests and incorrect OTP attempts. OTP digests are keyed;
plaintext codes are never persisted or returned. An email/password change after
issuing the challenge invalidates it. No account without a registered email can
use self-service recovery; an administrator must handle that case.

Run isolated tests (no real emails or accounts are touched):

```powershell
python -m unittest discover -s backend -p test_password_reset.py -v
```
