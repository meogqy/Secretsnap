"""ActivationCode: a single redeemable code in the inventory."""
from __future__ import annotations

from datetime import datetime

from sqlalchemy import BigInteger, DateTime, Index, String, func
from sqlalchemy.orm import Mapped, mapped_column

from luban_api.db import Base
from luban_api.models.enums import Tier


class ActivationCode(Base):
    """A single activation code in the inventory.

    - code_hash is the SHA-256 of the printed code; we never store the
      plain code.
    - tier tells the activation endpoint what membership to grant.
    - consumed_at / consumed_by_device are set on first use.
    - revoked_at lets us invalidate a code post-hoc (refund, fraud, ...).
    """

    __tablename__ = "activation_codes"

    code_hash: Mapped[str] = mapped_column(String(64), primary_key=True)
    tier: Mapped[str] = mapped_column(String(16), nullable=False, index=True)

    # Optional card expiry — distinct from membership expiry. After
    # card_expiry_at the code is no longer valid even if unused.
    card_expires_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    # Optional batch/series label (e.g. "2026-Q3-promotion") for
    # easier admin bookkeeping.
    batch: Mapped[str | None] = mapped_column(String(64), nullable=True, index=True)
    note: Mapped[str | None] = mapped_column(String(256), nullable=True)

    issued_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )
    consumed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    consumed_by_device: Mapped[str | None] = mapped_column(
        String(128), nullable=True, index=True
    )
    revoked_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    __table_args__ = (
        Index("ix_code_tier_active", "tier", "consumed_at", "revoked_at"),
    )

    @property
    def is_active(self) -> bool:
        return self.consumed_at is None and self.revoked_at is None
