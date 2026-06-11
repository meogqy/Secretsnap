"""Enumerations shared by models and schemas."""
from __future__ import annotations

from enum import StrEnum


class Tier(StrEnum):
    """会员等级.

    The string values are what we send on the wire — DO NOT rename
    without updating Android client.
    """

    FREE = "FREE"
    MONTHLY = "MONTHLY"
    YEARLY = "YEARLY"
    LIFETIME = "LIFETIME"
