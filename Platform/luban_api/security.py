"""Security helpers: HTTP Basic for admin, HMAC signature for activation."""
from __future__ import annotations

import hmac
import hashlib
import secrets
from datetime import datetime, timezone
from typing import Annotated

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBasic, HTTPBasicCredentials

from luban_api.config import get_settings


# ─────────────────────────── Admin HTTP Basic ───────────────────────────
_basic = HTTPBasic(auto_error=True)


def verify_admin(
    creds: Annotated[HTTPBasicCredentials, Depends(_basic)],
) -> str:
    """Verify admin HTTP Basic credentials. Returns the admin username."""
    settings = get_settings()
    user_ok = secrets.compare_digest(
        creds.username.encode("utf-8"),
        settings.admin_username.encode("utf-8"),
    )
    pwd_ok = secrets.compare_digest(
        creds.password.encode("utf-8"),
        settings.admin_password.encode("utf-8"),
    )
    if not (user_ok and pwd_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid admin credentials",
            headers={"WWW-Authenticate": "Basic"},
        )
    return creds.username


# ─────────────────────────── HMAC signature ───────────────────────────
def sign_activation(
    device_id: str,
    tier: str,
    expires_at: datetime | None,
) -> str:
    """
    Sign an activation record. The signature is what the client caches
    and shows back during heartbeat, allowing offline verification.

    Format: HMAC-SHA256( signing_key, "<device_id>|<tier>|<iso8601_expires>" )
    """
    settings = get_settings()
    exp_iso = expires_at.astimezone(timezone.utc).isoformat() if expires_at else "null"
    msg = f"{device_id}|{tier}|{exp_iso}".encode("utf-8")
    return hmac.new(
        settings.signing_key.encode("utf-8"),
        msg,
        hashlib.sha256,
    ).hexdigest()


def verify_signature(
    device_id: str,
    tier: str,
    expires_at: datetime | None,
    signature: str,
) -> bool:
    expected = sign_activation(device_id, tier, expires_at)
    return hmac.compare_digest(expected, signature)


# ─────────────────────────── Code hash ───────────────────────────
def hash_code(code: str) -> str:
    """Stable, lowercase hex digest of an activation code.

    We never store plain codes in the DB; we store this hash. The plain
    code only lives in the printed/emailed message to the customer.
    """
    return hashlib.sha256(code.strip().upper().encode("utf-8")).hexdigest()
