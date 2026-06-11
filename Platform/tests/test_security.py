"""Tests for security helpers."""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

from luban_api.security import hash_code, sign_activation, verify_signature


def test_hash_code_is_stable():
    assert hash_code("LL-LIF-ABCDEFGH") == hash_code("LL-LIF-ABCDEFGH")
    # Case-insensitive
    assert hash_code("ll-lif-abcdefgh") == hash_code("LL-LIF-ABCDEFGH")


def test_hash_code_differs_per_code():
    assert hash_code("LL-LIF-AAAAAAA1") != hash_code("LL-LIF-AAAAAAA2")


def test_signature_round_trip():
    now = datetime.now(timezone.utc)
    exp = now + timedelta(days=30)
    sig = sign_activation("dev-1", "MONTHLY", exp)
    assert verify_signature("dev-1", "MONTHLY", exp, sig) is True


def test_signature_lifetime():
    sig = sign_activation("dev-1", "LIFETIME", None)
    assert verify_signature("dev-1", "LIFETIME", None, sig) is True
    # And tampering
    assert verify_signature("dev-1", "MONTHLY", None, sig) is False


def test_signature_tamper_detected():
    exp = datetime.now(timezone.utc) + timedelta(days=30)
    sig = sign_activation("dev-1", "MONTHLY", exp)
    # Wrong device id
    assert verify_signature("dev-2", "MONTHLY", exp, sig) is False
    # Wrong tier
    assert verify_signature("dev-1", "YEARLY", exp, sig) is False
    # Wrong expiry
    assert verify_signature("dev-1", "MONTHLY", exp + timedelta(days=1), sig) is False
    # Garbage signature
    assert verify_signature("dev-1", "MONTHLY", exp, "x" * 64) is False
