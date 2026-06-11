"""Admin endpoints — generate / list / revoke activation codes.

The HTML UI is now a Vue SPA (web/dist) served at /admin. All actual
admin business logic is under /api/admin/* (JSON) and the SPA calls
those endpoints with admin auth. This file no longer renders any
HTML; the Jinja2 templates are kept for reference and only
/api/admin/* is exposed.
"""
from __future__ import annotations

from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from luban_api.deps import get_codes_repo
from luban_api.models.enums import Tier
from luban_api.security import verify_admin
from luban_api.services.code_gen import generate_codes
from luban_api.services.codes_repo import CodesRepo


# Note: only the JSON router is registered. The HTML router (/admin/*)
# was removed because the Vue SPA now occupies that path on the same
# FastAPI app.
api_router = APIRouter(prefix="/api/admin", tags=["admin"])


@api_router.post("/codes/generate")
async def api_generate(
    tier: Tier,
    count: int,
    batch: str | None = None,
    note: str | None = None,
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
) -> dict:
    if tier == Tier.FREE:
        raise HTTPException(400, "Cannot generate FREE codes")
    codes = generate_codes(tier, count)
    for c in codes:
        await repo.insert_code(
            code_hash=c.code_hash, tier=tier, batch=batch, note=note
        )
    await repo.session.commit()
    return {
        "count": len(codes),
        "codes": [c.code for c in codes],   # PLAIN codes — admin only
        "tier": tier,
        "generated_at": datetime.now(timezone.utc).isoformat(),
    }


@api_router.get("/codes")
async def api_list_codes(
    tier: Tier | None = None,
    batch: str | None = None,
    is_active: bool | None = None,
    limit: int = 100,
    offset: int = 0,
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
) -> dict:
    rows = await repo.list_codes(
        tier=tier, batch=batch, is_active=is_active, limit=limit, offset=offset
    )
    return {
        "count": len(rows),
        "codes": [
            {
                "code_hash": c.code_hash,
                "tier": c.tier,
                "batch": c.batch,
                "issued_at": c.issued_at.isoformat() if c.issued_at else None,
                "consumed_at": c.consumed_at.isoformat() if c.consumed_at else None,
                "consumed_by_device": c.consumed_by_device,
                "revoked_at": c.revoked_at.isoformat() if c.revoked_at else None,
            }
            for c in rows
        ],
    }


@api_router.post("/codes/{code_hash}/revoke")
async def api_revoke(
    code_hash: str,
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
) -> dict:
    code = await repo.get_code_by_hash(code_hash)
    if code is None:
        raise HTTPException(404, "Code not found")
    await repo.revoke_code(code)
    await repo.session.commit()
    return {"code_hash": code_hash, "revoked_at": code.revoked_at.isoformat()}


@api_router.get("/stats")
async def api_stats(
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
) -> dict:
    return await repo.stats()
