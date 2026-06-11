"""Activation: a single (device, code, membership) binding."""
from __future__ import annotations

from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, Index, String, func
from sqlalchemy.orm import Mapped, mapped_column

from luban_api.db import Base


class Activation(Base):
    """An activated membership on a specific device.

    - device_id is opaque (Android ID, install UUID, or whatever the
      client sends; we trust the client for v1).
    - expires_at is the real membership expiry — null means LIFETIME.
    - code_hash references ActivationCode, no FK because we want to
      preserve history even if a code is deleted.
    """

    __tablename__ = "activations"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    device_id: Mapped[str] = mapped_column(String(128), nullable=False, index=True)
    code_hash: Mapped[str] = mapped_column(
        String(64),
        ForeignKey("activation_codes.code_hash", ondelete="SET NULL"),
        nullable=True,
    )
    tier: Mapped[str] = mapped_column(String(16), nullable=False)
    started_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )
    expires_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    last_heartbeat_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    revoked_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    __table_args__ = (
        # A device can have multiple historical activations; the live
        # one is the latest non-revoked row.
        Index("ix_act_device_active", "device_id", "revoked_at", "expires_at"),
    )
