"""Schemas for /api/activate and /api/heartbeat."""
from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, Field, field_validator

from luban_api.models.enums import Tier


class ActivateRequest(BaseModel):
    code: str = Field(..., min_length=10, max_length=64, description="Plain code from the customer")
    device_id: str = Field(..., min_length=1, max_length=128, description="Opaque client device id")

    @field_validator("code")
    @classmethod
    def _upper_code(cls, v: str) -> str:
        return v.strip().upper()


class ActivateResponse(BaseModel):
    """What we hand back to a successfully activated client."""

    tier: Tier
    started_at: datetime
    expires_at: datetime | None = Field(None, description="null means LIFETIME")
    signature: str = Field(..., description="HMAC of (device_id|tier|expires_at) for offline check")
    server_time: datetime
    grace_until: datetime = Field(
        ...,
        description="When this activation becomes invalid if not heartbeated",
    )


class HeartbeatRequest(BaseModel):
    device_id: str = Field(..., min_length=1, max_length=128)
    tier: Tier
    expires_at: datetime | None
    signature: str = Field(..., min_length=64, max_length=64)


class HeartbeatResponse(BaseModel):
    valid: bool
    reason: str | None = Field(None, description="Why invalid, if so")
    tier: Tier | None = None
    expires_at: datetime | None = None
    grace_until: datetime | None = None
    server_time: datetime
