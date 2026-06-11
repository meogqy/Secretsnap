#!/usr/bin/env bash
# Resume installer from step 6 (Python deps) onward.
# Assumes step 1-5 already done (apt, app user, PG role+db, uv, chown).
set -euo pipefail

APP_USER="${APP_USER:-luban}"
APP_DIR="/opt/luban-api"
PG_HOST="172.18.0.4"
PG_PORT="5432"
PG_USER="luban_api"
PG_PASS="${PG_PASS:-luban_api}"
PY="python3.11"

export PGPASSWORD="${PG_ADMIN_PASS:-nZ8UbLGKWApJdT3D}"
PG_ADMIN_USER="${PG_ADMIN_USER:-central_admin}"

PSQL="psql -h $PG_HOST -p $PG_PORT -U $PG_ADMIN_USER -d postgres"
$PSQL -tAc "SELECT 1 FROM pg_database WHERE datname='luban'" | grep -q 1 \
  || { echo "DB luban not present — run full install.sh instead"; exit 1; }

echo ">> 6. Install Python deps (luban user)"
# /opt is a symlink to /home/opt on this host; luban can't write under
# /home/opt. Put the venv in /var/lib/luban-api/venv (real path) and point
# uv at it via UV_PROJECT_ENVIRONMENT. Cache stays in /opt/luban-api/.cache
# because we pre-created that with proper ownership.
VENV_DIR="/var/lib/luban-api/venv"
mkdir -p "$VENV_DIR"
chown "$APP_USER:$APP_USER" "$VENV_DIR"
sudo -u "$APP_USER" HOME=/opt/luban-api PATH=/usr/local/bin:/usr/bin:/bin \
  bash -c "UV_PROJECT_ENVIRONMENT=$VENV_DIR uv sync 2>&1 | tail -40"

echo ">> 7. Write .env (if missing)"
if [ ! -f "$APP_DIR/.env" ]; then
  cat > "$APP_DIR/.env" <<EOF
APP_ENV=production
APP_BASE_URL=https://luban.meogqy.com
DATABASE_URL=postgresql+asyncpg://$PG_USER:$PG_PASS@$PG_HOST:$PG_PORT/luban
SECRET_KEY=$($PY -c "import secrets; print(secrets.token_urlsafe(48))")
SIGNING_KEY=$($PY -c "import secrets; print(secrets.token_urlsafe(48))")
ADMIN_USERNAME=admin
ADMIN_PASSWORD=$($PY -c "import secrets; print(secrets.token_urlsafe(16))")
HEARTBEAT_GRACE_HOURS=24
BIND_CODE_TO_DEVICE=true
ACTIVATION_RATE_LIMIT=5
FREE_TIER_QUOTA=10
EOF
  chown "$APP_USER:$APP_USER" "$APP_DIR/.env"
  chmod 600 "$APP_DIR/.env"
  echo "  >> generated new .env at $APP_DIR/.env"
fi

echo ">> 8. Run migrations"
sudo -u "$APP_USER" HOME=/opt/luban-api PATH=/usr/local/bin:/usr/bin:/bin \
  bash -c "UV_PROJECT_ENVIRONMENT=/var/lib/luban-api/venv uv run alembic upgrade head 2>&1 | tail -20"

echo ">> 8b. Build Vue web (if web/dist not present)"
if [ -d "$APP_DIR/web" ] && [ ! -d "$APP_DIR/web/dist" ]; then
  if ! command -v pnpm &>/dev/null; then
    echo "  !! pnpm not found"
  else
    sudo -u "$APP_USER" HOME=/opt/luban-api PATH=/usr/local/bin:/usr/bin:/bin \
      bash -c "cd /opt/luban-api/web && pnpm install --frozen-lockfile=false 2>&1 | tail -20 && pnpm build 2>&1 | tail -30"
  fi
fi

echo ">> 9. Install systemd unit"
install -m 0644 "$APP_DIR/deploy/luban-api.service" /etc/systemd/system/luban-api.service
systemctl daemon-reload
systemctl enable luban-api.service
systemctl restart luban-api.service
sleep 2
systemctl is-active luban-api.service || { echo "  !! luban-api failed"; journalctl -u luban-api --no-pager -n 20; exit 1; }

echo ">> 10. Patch Caddyfile"
CADDY="/etc/caddy/Caddyfile"
if ! grep -q "/api/\*" "$CADDY"; then
  python3 - <<'PY'
import re, pathlib
p = pathlib.Path("/etc/caddy/Caddyfile")
text = p.read_text()
addition = """
\thandle /api/* {
\t\treverse_proxy localhost:8800
\t}
\thandle /admin/assets/* {
\t\troot * /opt/luban-api/web/dist
\t\theader Cache-Control "public, max-age=31536000, immutable"
\t\tfile_server
\t}
\thandle /admin {
\t\troot * /opt/luban-api/web/dist
\t\trewrite * /index.html
\t\tfile_server
\t}
\thandle /pricing {
\t\troot * /opt/luban-api/web/dist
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
  systemctl is-active caddy || { echo "  !! caddy failed"; exit 1; }
fi

echo
echo "============================================================"
echo "  Install complete."
echo "  Admin URL:  https://luban.meogqy.com/admin/"
echo "  Pricing:    https://luban.meogqy.com/pricing"
echo "  API:        https://luban.meogqy.com/api/plans"
echo "  Admin password: $(grep ADMIN_PASSWORD /opt/luban-api/.env | cut -d= -f2)"
echo "============================================================"
