"""Repository for ActivationCode + Activation.

Encapsulates all SQL so routers stay thin and testable.
"""
from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Sequence

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from luban_api.config import get_settings
from luban_api.models.activation import Activation
from luban_api.models.activation_code import ActivationCode
from luban_api.models.enums import Tier


# ── Tier → duration mapping for the activation logic ──
_TIER_DURATION_DAYS: dict[Tier, int | None] = {
    Tier.MONTHLY: 30,
    Tier.YEARLY: 365,
    Tier.LIFETIME: None,
}


class ActivateOutcome:
    """Result of an activation attempt. Routers turn this into HTTP."""

    SUCCESS = "SUCCESS"
    INVALID_CODE = "INVALID_CODE"
    CODE_CONSUMED = "CODE_CONSUMED"
    CODE_REVOKED = "CODE_REVOKED"
    CODE_EXPIRED = "CODE_EXPIRED"
    DEVICE_LIMIT = "DEVICE_LIMIT"
    INTERNAL = "INTERNAL"

    def __init__(
        self,
        status: str,
        *,
        activation: Activation | None = None,
        code: ActivationCode | None = None,
        detail: str | None = None,
    ):
        self.status = status
        self.activation = activation
        self.code = code
        self.detail = detail


class CodesRepo:
    def __init__(self, session: AsyncSession):
        self.session = session
        self.settings = get_settings()

    # ─── Reads ───
    async def get_code_by_hash(self, code_hash: str) -> ActivationCode | None:
        return await self.session.get(ActivationCode, code_hash)

    async def list_codes(
        self,
        *,
        tier: Tier | None = None,
        batch: str | None = None,
        is_active: bool | None = None,
        limit: int = 100,
        offset: int = 0,
    ) -> Sequence[ActivationCode]:
        stmt = select(ActivationCode)
        if tier is not None:
            stmt = stmt.where(ActivationCode.tier == tier.value)
        if batch is not None:
            stmt = stmt.where(ActivationCode.batch == batch)
        if is_active is True:
            stmt = stmt.where(
                ActivationCode.consumed_at.is_(None),
                ActivationCode.revoked_at.is_(None),
            )
        elif is_active is False:
            stmt = stmt.where(
                (ActivationCode.consumed_at.isnot(None))
                | (ActivationCode.revoked_at.isnot(None))
            )
        stmt = (
            stmt.order_by(ActivationCode.issued_at.desc())
            .offset(offset)
            .limit(limit)
        )
        return (await self.session.execute(stmt)).scalars().all()

    async def list_activations(
        self,
        *,
        device_id: str | None = None,
        limit: int = 100,
        offset: int = 0,
    ) -> Sequence[Activation]:
        stmt = select(Activation)
        if device_id is not None:
            stmt = stmt.where(Activation.device_id == device_id)
        stmt = stmt.order_by(Activation.started_at.desc()).offset(offset).limit(limit)
        return (await self.session.execute(stmt)).scalars().all()

    async def active_activation_for(
        self, device_id: str
    ) -> Activation | None:
        """Return the latest non-revoked activation for the device, if any."""
        now = datetime.now(timezone.utc)
        stmt = (
            select(Activation)
            .where(Activation.device_id == device_id)
            .where(Activation.revoked_at.is_(None))
            .where(
                (Activation.expires_at.is_(None))
                | (Activation.expires_at > now)
            )
            .order_by(Activation.started_at.desc())
            .limit(1)
        )
        return (await self.session.execute(stmt)).scalar_one_or_none()

    # ─── Writes ───
    async def insert_code(
        self,
        *,
        code_hash: str,
        tier: Tier,
        batch: str | None = None,
        note: str | None = None,
        card_expires_at: datetime | None = None,
    ) -> ActivationCode:
        obj = ActivationCode(
            code_hash=code_hash,
            tier=tier.value,
            batch=batch,
            note=note,
            card_expires_at=card_expires_at,
        )
        self.session.add(obj)
        await self.session.flush()
        return obj

    async def revoke_code(self, code: ActivationCode) -> None:
        code.revoked_at = datetime.now(timezone.utc)
        await self.session.flush()

    async def activate(
        self,
        *,
        code_hash: str,
        device_id: str,
    ) -> ActivateOutcome:
        """
        Atomically attempt to activate `code_hash` on `device_id`.

        Concurrency safety: we SELECT FOR UPDATE the code row, then
        check consumed_at, then mark consumed. Two concurrent calls
        with the same code will serialise on the row lock and only one
        will succeed.

        Returns an ActivateOutcome describing the result.
        """
        try:
            # Lock the code row for the duration of the transaction.
            stmt = (
                select(ActivationCode)
                .where(ActivationCode.code_hash == code_hash)
                .with_for_update()
            )
            code = (await self.session.execute(stmt)).scalar_one_or_none()
            if code is None:
                return ActivateOutcome(ActivateOutcome.INVALID_CODE)

            now = datetime.now(timezone.utc)

            if code.revoked_at is not None:
                return ActivateOutcome(
                    ActivateOutcome.CODE_REVOKED, code=code
                )

            if code.card_expires_at is not None and code.card_expires_at < now:
                return ActivateOutcome(
                    ActivateOutcome.CODE_EXPIRED, code=code
                )

            # Optional device-binding: a code can be used at most once
            # (across all devices) if BIND_CODE_TO_DEVICE is true.
            if self.settings.bind_code_to_device and code.consumed_at is not None:
                return ActivateOutcome(
                    ActivateOutcome.CODE_CONSUMED, code=code
                )

            tier = Tier(code.tier)
            duration_days = _TIER_DURATION_DAYS.get(tier, 30)
            expires_at = (
                None
                if duration_days is None
                else now + timedelta(days=duration_days)
            )

            code.consumed_at = now
            code.consumed_by_device = device_id

            activation = Activation(
                device_id=device_id,
                code_hash=code.code_hash,
                tier=code.tier,
                started_at=now,
                expires_at=expires_at,
                last_heartbeat_at=now,
            )
            self.session.add(activation)
            await self.session.flush()

            return ActivateOutcome(
                ActivateOutcome.SUCCESS, code=code, activation=activation
            )
        except Exception:
            # The router will turn this into a 500. We rollback here so
            # the session can be reused by the dependency.
            await self.session.rollback()
            return ActivateOutcome(ActivateOutcome.INTERNAL, detail="db error")

    async def record_heartbeat(
        self,
        *,
        device_id: str,
        tier: Tier,
        expires_at: datetime | None,
        signature: str,
    ) -> tuple[bool, str | None]:
        """Check that the device still has a valid activation matching
        the claimed (tier, expires_at, signature). Updates last_heartbeat
        on success. Returns (valid, reason)."""
        # We verify signature first to avoid touching the DB if the
        # client is clearly lying.
        from luban_api.security import sign_activation

        if not signature:
            return False, "missing signature"

        expected_sig = sign_activation(device_id, tier.value, expires_at)
        if not _safe_eq(signature, expected_sig):
            return False, "bad signature"

        act = await self.active_activation_for(device_id)
        if act is None:
            return False, "no active activation"

        if act.tier != tier.value:
            return False, "tier mismatch"

        # expiry compare: LIFETIME = null on both sides
        if (act.expires_at is None) != (expires_at is None):
            return False, "lifetime/expiry mismatch"
        if act.expires_at is not None and expires_at is not None:
            # Tolerate sub-second drift.
            if abs((act.expires_at - expires_at).total_seconds()) > 5:
                return False, "expiry mismatch"

        if act.revoked_at is not None:
            return False, "revoked"

        act.last_heartbeat_at = datetime.now(timezone.utc)
        await self.session.flush()
        return True, None

    # ─── Stats ───
    async def stats(self) -> dict:
        """Quick aggregate for the admin dashboard."""
        total = (
            await self.session.execute(select(func.count(ActivationCode.code_hash)))
        ).scalar_one()
        consumed = (
            await self.session.execute(
                select(func.count(ActivationCode.code_hash)).where(
                    ActivationCode.consumed_at.isnot(None)
                )
            )
        ).scalar_one()
        revoked = (
            await self.session.execute(
                select(func.count(ActivationCode.code_hash)).where(
                    ActivationCode.revoked_at.isnot(None)
                )
            )
        ).scalar_one()
        active_activations = (
            await self.session.execute(
                select(func.count(Activation.id)).where(
                    Activation.revoked_at.is_(None)
                )
            )
        ).scalar_one()
        return {
            "codes_total": total,
            "codes_consumed": consumed,
            "codes_revoked": revoked,
            "codes_unused": total - consumed - revoked,
            "activations_active": active_activations,
        }


def _safe_eq(a: str, b: str) -> bool:
    """Constant-time string comparison (defence in depth)."""
    if len(a) != len(b):
        return False
    result = 0
    for x, y in zip(a, b):
        result |= ord(x) ^ ord(y)
    return result == 0
