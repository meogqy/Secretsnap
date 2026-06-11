# syntax=docker/dockerfile:1.7
# ============================================================
# Stage 1: build the Vue admin/pricing SPA
# ============================================================
FROM node:22-alpine AS web

WORKDIR /web

# Pin pnpm to 10.32.1 (matches package.json#packageManager). Avoids
# corepack picking up pnpm 11, which changed the build-scripts API.
RUN corepack disable \
 && npm install -g pnpm@10.32.1 \
 && pnpm --version

COPY web/package.json web/pnpm-lock.yaml* ./
# pnpm 10+ blocks postinstall scripts by default; the whitelist in
# package.json#pnpm.onlyBuiltDependencies re-enables esbuild,
# @parcel/watcher, vue-demi.
RUN pnpm install --frozen-lockfile

COPY web/ ./
RUN pnpm build

# ============================================================
# Stage 2: FastAPI runtime
# ============================================================
FROM python:3.11-slim-bookworm AS api

# System deps for healthcheck
# Note: python:3.11-slim currently uses debian trixie (testing) which has
# unstable mirrors. Use the -bookworm tag for production stability.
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
