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
docker compose -f docker-compose.yml run --rm api \
  alembic upgrade head

echo ">> 7. Patch Caddyfile to add /api + /admin + /pricing reverse-proxy"
CADDY="/etc/caddy/Caddyfile"
if ! grep -q "/api/\*" "$CADDY"; then
  python3 - <<'PY'
import re, pathlib
p = pathlib.Path("/etc/caddy/Caddyfile")
text = p.read_text()
addition = """
\thandle /api/* {
\t\treverse_proxy 127.0.0.1:8800
\t}
\thandle /admin/assets/* {
\t\troot * /opt/privatealbum/Platform/web/dist
\t\theader Cache-Control "public, max-age=31536000, immutable"
\t\tfile_server
\t}
\thandle /admin {
\t\troot * /opt/privatealbum/Platform/web/dist
\t\trewrite * /index.html
\t\tfile_server
\t}
\thandle /pricing {
\t\troot * /opt/privatealbum/Platform/web/dist
\t\trewrite * /index.html
\t\tfile_server
\t}
"""
m = re.search(r"(luban\.meogqy\.com\s*\{)(.*?)(\n\})", text, re.S)
if not m: raise SystemExit("no luban block")
block = m.group(2)
idx = block.rfind("\thandle {")
if idx == -1: raise SystemExit("no catch-all handle")
new_block = block[:idx] + addition + block[idx:]
new_text = text[:m.start(2)] + new_block + text[m.end(2):]
p.write_text(new_text)
print("Patched Caddyfile")
PY
  /usr/bin/caddy validate --config "$CADDY" || { echo "Caddy invalid"; exit 1; }
  pkill -f "caddy run --environ" || true
  sleep 1
  systemctl start caddy
  sleep 1
  systemctl is-active caddy
fi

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
