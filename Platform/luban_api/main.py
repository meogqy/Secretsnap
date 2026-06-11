"""FastAPI application entrypoint."""
from __future__ import annotations

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from slowapi import Limiter
from slowapi.util import get_remote_address
from starlette.responses import JSONResponse

from luban_api.config import get_settings
from luban_api.db import close_db, init_db
from luban_api.routers import activate, admin, heartbeat, plans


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

    return app


# uvicorn target
app = create_app()
