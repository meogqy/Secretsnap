"""Configuration loaded from environment variables / .env file."""
from __future__ import annotations

from functools import lru_cache
from typing import Literal

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # ── Server ──
    app_env: Literal["development", "staging", "production"] = "development"
    app_host: str = "0.0.0.0"
    app_port: int = 8800
    app_base_url: str = "https://luban.meogqy.com"
    app_log_level: str = "INFO"

    # ── Database ──
    database_url: str = Field(
        default="postgresql+asyncpg://luban_api:luban_api@localhost:5432/luban"
    )
    db_echo: bool = False
    db_pool_size: int = 5
    db_max_overflow: int = 10

    # ── Security ──
    secret_key: str = "dev-secret-please-change"
    signing_key: str = "dev-signing-key-please-change"

    # ── Admin (HTTP Basic) ──
    admin_username: str = "admin"
    admin_password: str = "change-me"

    # ── Behaviour ──
    activation_rate_limit: int = 5        # per IP per hour
    bind_code_to_device: bool = True     # 1 code = 1 device
    heartbeat_grace_hours: int = 24      # offline grace window

    # ── Free tier quota ──
    free_tier_quota: int = 10


@lru_cache
def get_settings() -> Settings:
    return Settings()
