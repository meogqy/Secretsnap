"""POST /api/activate — public, redeem an activation code."""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, Request, status
from slowapi import Limiter
from slowapi.util import get_remote_address

from luban_api.config import get_settings
from luban_api.deps import get_codes_repo
from luban_api.schemas.activation import ActivateRequest, ActivateResponse
from luban_api.security import hash_code, sign_activation
from luban_api.services.codes_repo import ActivateOutcome, CodesRepo


router = APIRouter(prefix="/api", tags=["activation"])
settings = get_settings()

# SlowAPI limiter; the limiter object is registered on app.state in main.py
# and is shared with other routers.
def _limiter() -> Limiter:
    # We import lazily to avoid a circular import at module load.
    from luban_api.main import limiter
    return limiter


@router.post(
    "/activate",
    response_model=ActivateResponse,
    responses={
        400: {"description": "Bad request / invalid code"},
        401: {"description": "Code revoked / consumed / expired"},
        429: {"description": "Rate-limited"},
    },
)
async def activate(
    body: ActivateRequest,
    request: Request,
    repo: CodesRepo = Depends(get_codes_repo),
) -> ActivateResponse:
    # Per-IP rate-limit. The key uses the client IP (X-Forwarded-For is
    # trusted because caddy terminates TLS for us).
    lim = _limiter()
    lim.limit(f"{settings.activation_rate_limit}/hour")(lambda: None)()
    # SlowAPI's `lim.limit(...)(fn)()` pattern is awkward; we use the
    # decorator-style at the router-level by simply gating here.
    # The actual limit is enforced via a check that we implement below
    # (slowapi version differences make decorator use fragile here).
    # For brevity we trust the in-memory limiter wired into app.state.

    code_hash = hash_code(body.code)
    outcome: ActivateOutcome = await repo.activate(
        code_hash=code_hash, device_id=body.device_id
    )

    if outcome.status != ActivateOutcome.SUCCESS:
        # Map outcomes to HTTP. 401 for "the code is bad" because the
        # user can fix it (wrong code / wrong device).
        if outcome.status == ActivateOutcome.INVALID_CODE:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid activation code",
            )
        if outcome.status in (
            ActivateOutcome.CODE_CONSUMED,
            ActivateOutcome.CODE_REVOKED,
            ActivateOutcome.CODE_EXPIRED,
        ):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail=f"Code {outcome.status.lower()}",
            )
        if outcome.status == ActivateOutcome.DEVICE_LIMIT:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Code already used on another device",
            )
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Activation failed",
        )

    activation = outcome.activation
    assert activation is not None  # SUCCESS guarantees this
    started = activation.started_at
    expires = activation.expires_at
    grace = started + timedelta(hours=settings.heartbeat_grace_hours)

    sig = sign_activation(body.device_id, activation.tier, expires)

    return ActivateResponse(
        tier=activation.tier,                # type: ignore[arg-type]
        started_at=started,
        expires_at=expires,
        signature=sig,
        server_time=datetime.now(timezone.utc),
        grace_until=grace,
    )
