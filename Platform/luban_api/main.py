"""FastAPI application entrypoint."""
from __future__ import annotations

import logging
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from slowapi import Limiter
from slowapi.util import get_remote_address
from starlette.responses import JSONResponse

from luban_api.config import get_settings
from luban_api.db import close_db, init_db
from luban_api.routers import activate, admin, heartbeat, plans

WEB_DIST = Path(__file__).resolve().parent.parent / "web" / "dist"


# ───────────── SlowAPI limiter (shared across routers) ─────────────
limiter = Limiter(key_func=get_remote_address)


@asynccontextmanager
async def lifespan(app: FastAPI):
    settings = get_settings()
    logging.basicConfig(
        level=settings.app_log_level,
        format="%(asctime)s %(levelname)s %(name)s :: %(message)s",
    )
    log = logging.getLogger("luban_api")
    log.info("Starting Luban Platform (env=%s)", settings.app_env)
    init_db()
    log.info("Database engine ready")
    yield
    log.info("Shutting down")
    await close_db()


def create_app() -> FastAPI:
    settings = get_settings()
    log = logging.getLogger("luban_api")
    app = FastAPI(
        title="Luban Platform",
        version="0.1.0",
        description="鲁班锁 Luban Lock — 卡密激活 / 会员校验 / 推送",
        lifespan=lifespan,
    )

    # SlowAPI: rate limiter state
    app.state.limiter = limiter

    # Routers
    app.include_router(plans.router)
    app.include_router(activate.router)
    app.include_router(heartbeat.router)
    app.include_router(admin.router)
    app.include_router(admin.api_router)

    @app.get("/")
    async def root() -> dict:
        return {
            "service": "luban-platform",
            "version": "0.1.0",
            "docs": "/docs",
            "admin": "/admin/",
        }

    @app.get("/health")
    async def health() -> dict:
        return {"status": "ok"}

    # Static SPA: serve the Vue admin/pricing bundle straight out of
    # the image's /app/web/dist. Caddy reverse-proxies /admin/* and
    # /pricing/* to this same :8800 service (see patch-caddy.py).
    if WEB_DIST.is_dir():
        app.mount(
            "/admin",
            StaticFiles(directory=str(WEB_DIST), html=True, check_dir=False),
            name="admin-spa",
        )
        app.mount(
            "/pricing",
            StaticFiles(directory=str(WEB_DIST), html=True, check_dir=False),
            name="pricing-spa",
        )
        app.mount(
            "/admin/assets",
            StaticFiles(directory=str(WEB_DIST / "assets"), check_dir=False),
            name="admin-assets",
        )
        log.info("Mounted SPA from %s", WEB_DIST)
    else:
        log.warning("web/dist not found at %s — SPA routes will 404", WEB_DIST)

    return app


# uvicorn target
app = create_app()
