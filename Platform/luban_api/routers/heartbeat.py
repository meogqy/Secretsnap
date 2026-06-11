"""POST /api/heartbeat — public, validate that a cached membership
is still authoritative on the server side.

The client sends (device_id, tier, expires_at, signature). The server
recomputes the signature with its signing_key and compares. If the
server-side state has changed (revoked, expired, tier downgraded)
the heartbeat returns valid=False and the client should fall back
to the free tier.
"""
from __future__ import annotations

from datetime import datetime, timezone

from fastapi import APIRouter, Depends

from luban_api.deps import get_codes_repo
from luban_api.schemas.activation import HeartbeatRequest, HeartbeatResponse
from luban_api.services.codes_repo import CodesRepo


router = APIRouter(prefix="/api", tags=["activation"])


@router.post("/heartbeat", response_model=HeartbeatResponse)
async def heartbeat(
    body: HeartbeatRequest,
    repo: CodesRepo = Depends(get_codes_repo),
) -> HeartbeatResponse:
    valid, reason = await repo.record_heartbeat(
        device_id=body.device_id,
        tier=body.tier,
        expires_at=body.expires_at,
        signature=body.signature,
    )
    if valid:
        return HeartbeatResponse(
            valid=True,
            reason=None,
            tier=body.tier,
            expires_at=body.expires_at,
            server_time=datetime.now(timezone.utc),
        )
    return HeartbeatResponse(
        valid=False,
        reason=reason or "unknown",
        server_time=datetime.now(timezone.utc),
    )
