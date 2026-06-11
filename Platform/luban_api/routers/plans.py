"""GET /api/plans — public, returns the current plan catalogue."""
from __future__ import annotations

from datetime import datetime, timezone

from fastapi import APIRouter, Depends

from luban_api.config import get_settings
from luban_api.schemas.common import Plan, PlansResponse
from luban_api.models.enums import Tier


router = APIRouter(prefix="/api", tags=["plans"])


# Hard-coded plan catalogue for v1. Later we can move to DB / config.
_PLANS: list[Plan] = [
    Plan(
        id=Tier.FREE,
        name_zh="免费版",
        name_en="Free",
        price_cny=0.0,
        duration_days=None,
        storage_quota=10,
        benefits=[
            "可导入 10 张照片或视频",
            "AES-256 本地加密",
            "导入后可选择真删原文件",
        ],
        sort_order=0,
    ),
    Plan(
        id=Tier.MONTHLY,
        name_zh="月度会员",
        name_en="Monthly",
        price_cny=9.9,
        duration_days=30,
        storage_quota=None,
        benefits=[
            "不限制照片/视频数量",
            "30 天有效期",
            "免费版全部功能",
        ],
        sort_order=1,
    ),
    Plan(
        id=Tier.YEARLY,
        name_zh="年度会员",
        name_en="Yearly",
        price_cny=99.0,
        duration_days=365,
        storage_quota=None,
        benefits=[
            "不限制照片/视频数量",
            "365 天有效期",
            "免费版全部功能",
            "比月度更划算 (省 ¥19)",
        ],
        sort_order=2,
    ),
    Plan(
        id=Tier.LIFETIME,
        name_zh="终身会员",
        name_en="Lifetime",
        price_cny=199.0,
        duration_days=None,
        storage_quota=None,
        benefits=[
            "不限制照片/视频数量",
            "永久有效",
            "免费版全部功能",
            "一次购买永久使用",
        ],
        sort_order=3,
    ),
]


@router.get("/plans", response_model=PlansResponse)
async def get_plans() -> PlansResponse:
    """Return the current plan catalogue. Cached aggressively on the
    client (rarely changes)."""
    settings = get_settings()
    return PlansResponse(
        plans=_PLANS,
        free_tier_quota=settings.free_tier_quota,
        server_time=datetime.now(timezone.utc),
    )
