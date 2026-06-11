"""Tests for the activation-code generator."""
from __future__ import annotations

import re

import pytest

from luban_api.models.enums import Tier
from luban_api.services.code_gen import (
    _ALPHABET,
    format_code,
    generate_code,
    generate_codes,
)


_PATTERN = re.compile(r"^LL-(MON|YEA|LIF)-[" + re.escape(_ALPHABET) + r"]{8}$")


def test_generate_code_format():
    c = generate_code(Tier.MONTHLY)
    assert _PATTERN.match(c.code), f"bad format: {c.code}"
    assert c.code.startswith("LL-MON-")
    assert len(c.code_hash) == 64  # SHA-256 hex


def test_generate_code_unique():
    seen = {generate_code(Tier.LIFETIME).code_hash for _ in range(100)}
    assert len(seen) == 100, "expected all unique hashes in 100 trials"


def test_generate_codes_bulk():
    codes = generate_codes(Tier.YEARLY, 50)
    assert len(codes) == 50
    hashes = {c.code_hash for c in codes}
    assert len(hashes) == 50, "expected all unique"
    for c in codes:
        assert c.code.startswith("LL-YEA-")
        assert _PATTERN.match(c.code)


@pytest.mark.parametrize("tier", [Tier.MONTHLY, Tier.YEARLY, Tier.LIFETIME])
def test_all_tiers_supported(tier):
    c = generate_code(tier)
    assert _PATTERN.match(c.code)


def test_free_tier_rejected():
    with pytest.raises(ValueError):
        generate_code(Tier.FREE)


def test_invalid_count():
    with pytest.raises(ValueError):
        generate_codes(Tier.MONTHLY, 0)
    with pytest.raises(ValueError):
        generate_codes(Tier.MONTHLY, -1)
    with pytest.raises(ValueError):
        generate_codes(Tier.MONTHLY, 20_000)


def test_format_code_round_trip():
    body = "ABCDEFGH"
    code = format_code(Tier.MONTHLY, body)
    assert code == "LL-MON-ABCDEFGH"


def test_format_code_validates_alphabet():
    with pytest.raises(ValueError):
        format_code(Tier.MONTHLY, "ABC0EFGH")  # '0' is excluded
    with pytest.raises(ValueError):
        format_code(Tier.MONTHLY, "SHORT")     # wrong length
