"""Admin endpoints — generate / list / revoke activation codes.

Mounted under both /admin (HTML) and /api/admin (JSON) for ergonomic
use. The HTML UI is a simple Jinja2 dashboard; the JSON endpoint
enables scripting (e.g. bulk issuance from a CI script).
"""
from __future__ import annotations

from datetime import datetime, timezone
from pathlib import Path

from fastapi import APIRouter, Depends, Form, HTTPException, Request, status
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.ext.asyncio import AsyncSession

from luban_api.db import get_session
from luban_api.deps import get_codes_repo
from luban_api.models.enums import Tier
from luban_api.security import verify_admin
from luban_api.services.code_gen import generate_codes
from luban_api.services.codes_repo import CodesRepo


router = APIRouter(prefix="/admin", tags=["admin"])
api_router = APIRouter(prefix="/api/admin", tags=["admin"])

_TEMPLATE_DIR = Path(__file__).resolve().parents[1] / "web" / "templates"
templates = Jinja2Templates(directory=str(_TEMPLATE_DIR))


# ──────────────────────────── HTML ────────────────────────────
@router.get("/", response_class=HTMLResponse)
async def admin_home(
    request: Request,
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
):
    stats = await repo.stats()
    recent_codes = await repo.list_codes(limit=20)
    return templates.TemplateResponse(
        "index.html",
        {
            "request": request,
            "admin_user": user,
            "stats": stats,
            "recent_codes": recent_codes,
            "tiers": [t for t in Tier if t != Tier.FREE],
        },
    )


@router.post("/codes/generate", response_class=RedirectResponse)
async def admin_generate(
    request: Request,
    tier: str = Form(...),
    count: int = Form(..., ge=1, le=1000),
    batch: str = Form(None),
    note: str = Form(None),
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
):
    try:
        tier_enum = Tier(tier)
    except ValueError:
        raise HTTPException(400, f"Invalid tier: {tier}")
    if tier_enum == Tier.FREE:
        raise HTTPException(400, "Cannot generate FREE codes")

    codes = generate_codes(tier_enum, count)
    for c in codes:
        await repo.insert_code(
            code_hash=c.code_hash,
            tier=tier_enum,
            batch=batch or None,
            note=note or None,
        )
    await repo.session.commit()
    return RedirectResponse(url="/admin/?generated=" + str(len(codes)), status_code=303)


@router.post("/codes/{code_hash}/revoke", response_class=RedirectResponse)
async def admin_revoke(
    code_hash: str,
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
):
    code = await repo.get_code_by_hash(code_hash)
    if code is None:
        raise HTTPException(404, "Code not found")
    await repo.revoke_code(code)
    await repo.session.commit()
    return RedirectResponse(url="/admin/?revoked=1", status_code=303)


@router.get("/codes", response_class=HTMLResponse)
async def admin_codes(
    request: Request,
    tier: Tier | None = None,
    batch: str | None = None,
    is_active: bool | None = None,
    repo: CodesRepo = Depends(get_codes_repo),
    user: str = Depends(verify_admin),
):
    codes = await repo.list_codes(tier=tier, batch=batch, is_active=is_active, limit=200)
    return templates.TemplateResponse(
        "codes.html",
        {
            "request": request,
            "admin_user": user,
            "codes": codes,
            "tier": tier,
            "batch": batch,
            "is_active": is_active,
            "tiers": [t for t in Tier if t != Tier.FREE],
        },
    )


# ──────────────────────────── JSON (scriptable) ────────────────────────────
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
