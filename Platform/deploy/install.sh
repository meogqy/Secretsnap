#!/usr/bin/env bash
# One-shot installer for the cloud side. Run as root on the server.
# Assumes: caddy is already serving luban.meogqy.com, central-postgres
# is up, git is installed, and the luban-api repo is reachable from
# this host.
#
#   # On the server:
#   git clone git@github.com:meogqy/Privatealbum.git /opt/privatealbum
#   cd /opt/privatealbum/Platform
#   cp .env.production.example .env.production  # edit secrets
#   bash deploy/install.sh
#
set -euo pipefail

REPO_DIR="${REPO_DIR:-/opt/privatealbum}"
APP_DIR="$REPO_DIR/Platform"

echo ">> 0. Pre-flight: docker + compose"
if ! command -v docker &>/dev/null; then
  echo "  !! docker not installed; install via:"
  echo "     curl -fsSL https://get.docker.com | sh"
  exit 1
fi
docker compose version || { echo "  !! docker compose plugin missing"; exit 1; }
if ! docker ps &>/dev/null; then
  echo "  !! current user can't talk to docker daemon"
  exit 1
fi

echo ">> 1. Sanity: central-postgres reachable"
if ! docker inspect central-postgres &>/dev/null; then
  echo "  !! central-postgres container not found; this host relies on it"
  exit 1
fi

echo ">> 2. Pull latest code (if not first run)"
if [ -d "$REPO_DIR/.git" ]; then
  (cd "$REPO_DIR" && git pull --rebase --autostash)
else
  git clone git@github.com:meogqy/Privatealbum.git "$REPO_DIR"
fi

echo ">> 3. Ensure PG role + database on central-postgres"
ADMIN_PSQL="docker exec -e PGPASSWORD=nZ8UbLGKWApJdT3D central-postgres psql -U central_admin -d postgres"
# Run inside the central-postgres container so it can reach its own DB.
docker exec -e PGPASSWORD=nZ8UbLGKWApJdT3D central-postgres \
  psql -U central_admin -d postgres -tAc "SELECT 1 FROM pg_roles WHERE rolname='luban_api'" \
  | grep -q 1 \
  || docker exec -e PGPASSWORD=nZ8UbLGKWApJdT3D central-postgres \
       psql -U central_admin -d postgres -c "CREATE USER luban_api WITH PASSWORD 'luban_api' CREATEDB;"
docker exec -e PGPASSWORD=nZ8UbLGKWApJdT3D central-postgres \
  psql -U central_admin -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='luban'" \
  | grep -q 1 \
  || docker exec -e PGPASSWORD=nZ8UbLGKWApJdT3D central-postgres \
       psql -U central_admin -d postgres -c "CREATE DATABASE luban OWNER luban_api;"

echo ">> 4. Generate .env.production if missing"
cd "$APP_DIR"
if [ ! -f .env.production ]; then
  cat > .env.production <<EOF
APP_ENV=production
APP_BASE_URL=https://luban.meogqy.com
DATABASE_URL=postgresql+asyncpg://luban_api:luban_api@host.docker.internal:5432/luban
SECRET_KEY=$(python3 -c "import secrets; print(secrets.token_urlsafe(48))")
SIGNING_KEY=$(python3 -c "import secrets; print(secrets.token_urlsafe(48))")
ADMIN_USERNAME=admin
ADMIN_PASSWORD=$(python3 -c "import secrets; print(secrets.token_urlsafe(16))")
HEARTBEAT_GRACE_HOURS=24
BIND_CODE_TO_DEVICE=true
ACTIVATION_RATE_LIMIT=5
FREE_TIER_QUOTA=10
EOF
  chmod 600 .env.production
  echo "  >> generated .env.production (admin password below)"
fi

echo ">> 5. Build + start the luban-api container"
docker compose -f docker-compose.yml build
docker compose -f docker-compose.yml up -d

echo ">> 6. Run migrations"
# We use `docker run --network host` instead of `docker compose run` so
# the migration container can reach the host (and central-postgres via
# the published 5432 port). This is needed because the api service uses
# network_mode: host.
docker run --rm --network host \
  -e DATABASE_URL="postgresql+asyncpg://luban_api:luban_api@host.docker.internal:5432/luban" \
  -e UV_PROJECT_ENVIRONMENT=/app/.venv \
  -w /app \
  -v "$APP_DIR":/app \
  luban-platform:latest \
  alembic upgrade head

echo ">> 7. Patch Caddyfile to add /api + /admin + /pricing reverse-proxy"
python3 "$APP_DIR/deploy/patch-caddy.py"

echo
echo "============================================================"
echo "  Install complete (docker mode)."
echo
echo "  Admin URL:  https://luban.meogqy.com/admin/"
echo "  Pricing:    https://luban.meogqy.com/pricing"
echo "  API:        https://luban.meogqy.com/api/plans"
echo
echo "  Admin password: $(grep ADMIN_PASSWORD "$APP_DIR/.env.production" | cut -d= -f2)"
echo
echo "  Update + redeploy later:"
echo "    cd $REPO_DIR && git pull"
echo "    cd $APP_DIR  && docker compose build && docker compose up -d"
echo "============================================================"
