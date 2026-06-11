"""Schemas for /api/plans and shared types."""
from __future__ import annotations

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field

from luban_api.models.enums import Tier


class Plan(BaseModel):
    """A membership plan visible to the client."""

    id: Tier = Field(..., description="Stable plan id")
    name_zh: str = Field(..., description="Chinese display name")
    name_en: str = Field(..., description="English display name")
    price_cny: float = Field(..., description="Price in CNY (yuan)")
    duration_days: int | None = Field(
        ..., description="Validity in days; null = lifetime"
    )
    storage_quota: int | None = Field(
        ..., description="Max photos; null = unlimited"
    )
    benefits: list[str] = Field(default_factory=list)
    sort_order: int = Field(..., description="Display ordering (ascending)")


class PlansResponse(BaseModel):
    plans: list[Plan]
    free_tier_quota: int = Field(..., description="Photos allowed on free tier")
    server_time: datetime


class ErrorResponse(BaseModel):
    error: str
    detail: str | None = None
    code: Literal[
        "INVALID_CODE",
        "CODE_CONSUMED",
        "CODE_REVOKED",
        "CODE_EXPIRED",
        "DEVICE_LIMIT",
        "RATE_LIMITED",
        "INTERNAL",
    ] | None = None
