"""Activation-code generation.

We use a 16-character random body drawn from a Base32 alphabet that
excludes the visually-confusing chars 0/O/1/I/L. The prefix encodes
the tier so admins / customers can spot a plan at a glance.

    LL-MON-XXXXXXXX    月度 (9.9)
    LL-YEA-XXXXXXXX    年度 (99)
    LL-LIF-XXXXXXXX    终身 (199)
"""
from __future__ import annotations

import secrets
import string
from dataclasses import dataclass

from luban_api.models.enums import Tier


# Crockford-ish Base32: removes 0/O/1/I/L for OCR-friendliness.
# We keep uppercase for printability and include a dash separator.
_ALPHABET = "23456789ABCDEFGHJKMNPQRSTUVWXYZ"  # 31 chars; 8 missing vs full
_BODY_LEN = 8
# 31^8 ≈ 8.5e11 — plenty of entropy (~40 bits) for a non-financial code.

_TIER_PREFIX: dict[Tier, str] = {
    Tier.MONTHLY: "MON",
    Tier.YEARLY: "YEA",
    Tier.LIFETIME: "LIF",
}

# Brand prefix is constant; the second segment is the tier.
_BRAND = "LL"


@dataclass(frozen=True, slots=True)
class GeneratedCode:
    code: str           # full formatted string, e.g. "LL-MON-7K3F9P2N"
    code_hash: str      # SHA-256 of the code (ready to insert into DB)


def _gen_body() -> str:
    return "".join(secrets.choice(_ALPHABET) for _ in range(_BODY_LEN))


def generate_code(tier: Tier) -> GeneratedCode:
    """Generate a single activation code for the given tier.

    Imported lazily to avoid a circular import (security -> services).
    """
    from luban_api.security import hash_code

    if tier == Tier.FREE:
        raise ValueError("Cannot generate codes for FREE tier")

    prefix = _TIER_PREFIX[tier]
    code = f"{_BRAND}-{prefix}-{_gen_body()}"
    return GeneratedCode(code=code, code_hash=hash_code(code))


def generate_codes(tier: Tier, count: int) -> list[GeneratedCode]:
    """Bulk generation. All codes are unique within the call (but the
    caller's DB layer must still enforce uniqueness on code_hash)."""
    if count <= 0:
        raise ValueError("count must be positive")
    if count > 10_000:
        raise ValueError("count too large; chunk into 10k batches")

    seen: set[str] = set()
    out: list[GeneratedCode] = []
    while len(out) < count:
        c = generate_code(tier)
        if c.code_hash in seen:
            continue
        seen.add(c.code_hash)
        out.append(c)
    return out


# Public helper: format a plain body to the canonical code (for tests).
def format_code(tier: Tier, body: str) -> str:
    body = body.upper()
    if not all(c in _ALPHABET for c in body) or len(body) != _BODY_LEN:
        raise ValueError("Invalid body for the canonical alphabet")
    return f"{_BRAND}-{_TIER_PREFIX[tier]}-{body}"
