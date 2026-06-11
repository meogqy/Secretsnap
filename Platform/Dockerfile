# syntax=docker/dockerfile:1.7
# ============================================================
# Stage 1: build the Vue admin/pricing SPA
# ============================================================
FROM swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/library/node:22-alpine AS web

WORKDIR /web

# Pin pnpm to 10.32.1 (matches package.json#packageManager). Avoids
# corepack picking up pnpm 11, which changed the build-scripts API.
RUN corepack disable \
 && npm install -g pnpm@10.32.1 \
 && pnpm --version

# Use Chinese npm mirror for faster installs inside China
RUN pnpm config set registry https://registry.npmmirror.com

COPY web/package.json web/pnpm-lock.yaml* ./
# pnpm 10+ blocks postinstall scripts by default; the whitelist in
# package.json#pnpm.onlyBuiltDependencies re-enables esbuild,
# @parcel/watcher, vue-demi.
RUN --mount=type=cache,target=/root/.local/share/pnpm/store,sharing=locked \
    pnpm install --frozen-lockfile

COPY web/ ./
RUN pnpm build

# ============================================================
# Stage 2: FastAPI runtime
# ============================================================
FROM swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/library/python:3.11-slim AS api

# ---------- Layer 1: system deps + apt mirror switch ----------
# Switch Debian mirrors to Aliyun (same approach as Pandas backend)
# before any apt-get, otherwise the install will hang on slow
# deb.debian.org from this server.
RUN set -eux; \
    if [ -f /etc/apt/sources.list.d/debian.sources ]; then \
        sed -i 's|deb.debian.org|mirrors.aliyun.com|g' /etc/apt/sources.list.d/debian.sources; \
        sed -i 's|security.debian.org|mirrors.aliyun.com|g' /etc/apt/sources.list.d/debian.sources; \
    elif [ -f /etc/apt/sources.list ]; then \
        sed -i 's|deb.debian.org|mirrors.aliyun.com|g' /etc/apt/sources.list; \
        sed -i 's|security.debian.org|mirrors.aliyun.com|g' /etc/apt/sources.list; \
    fi; \
    apt-get update; \
    apt-get install -y --no-install-recommends curl; \
    rm -rf /var/lib/apt/lists/*

# Use Aliyun PyPI mirror for uv/pip
ENV UV_INDEX_URL=https://mirrors.aliyun.com/pypi/simple \
    PIP_INDEX_URL=https://mirrors.aliyun.com/pypi/simple

WORKDIR /app

# Install uv (fast package manager). Pulled from the standard registry
# since ghcr.io isn't mirrored on swr.cn-north-4. The download is small
# (~30MB) so this is fast enough.
COPY --from=ghcr.io/astral-sh/uv:0.5.0 /uv /uvx /usr/local/bin/

# Copy backend project
COPY pyproject.toml uv.lock* README.md ./
COPY luban_api ./luban_api
COPY alembic ./alembic
COPY alembic.ini ./

# Install deps (no dev). Use BuildKit cache mount so repeated builds
# (typical on `git pull` + redeploy) reuse the downloaded wheels.
RUN --mount=type=cache,target=/root/.cache/uv,sharing=locked \
    uv sync --no-dev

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
