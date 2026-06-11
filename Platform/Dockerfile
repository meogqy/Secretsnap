# syntax=docker/dockerfile:1.7
# ============================================================
# Stage 1: build the Vue admin/pricing SPA
# ============================================================
FROM node:22-alpine AS web

WORKDIR /web

# Install pnpm via corepack (matches repo's packageManager pin)
RUN corepack enable

COPY web/package.json web/pnpm-lock.yaml* ./
# pnpm 10+ blocks postinstall scripts by default. The whitelist lives in
# package.json#pnpm.onlyBuiltDependencies, but pnpm still needs the lockfile
# to be present (and trusted) to honor it. --no-frozen-lockfile lets pnpm
# create/refresh the lock, and --allow-build explicitly runs the postinstall
# scripts for the allowed packages.
RUN pnpm install --no-frozen-lockfile --allow-build=esbuild --allow-build=@parcel/watcher --allow-build=vue-demi

COPY web/ ./
RUN pnpm build

# ============================================================
# Stage 2: FastAPI runtime
# ============================================================
FROM python:3.11-slim AS api

# System deps for asyncpg wheels and healthcheck
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install uv (fast package manager)
COPY --from=ghcr.io/astral-sh/uv:0.5.0 /uv /uvx /usr/local/bin/

# Copy backend project
COPY pyproject.toml uv.lock* ./
COPY luban_api ./luban_api
COPY alembic ./alembic
COPY alembic.ini ./

# Install deps (no dev)
RUN uv sync --no-dev

# Copy built SPA from stage 1
COPY --from=web /web/dist /app/web/dist

ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

EXPOSE 8800

# Healthcheck
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -fsS http://127.0.0.1:8800/health || exit 1

CMD ["uvicorn", "luban_api.main:app", "--host", "0.0.0.0", "--port", "8800", "--proxy-headers", "--forwarded-allow-ips=127.0.0.1"]
