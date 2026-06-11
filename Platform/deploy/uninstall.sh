#!/usr/bin/env bash
# Roll back anything the previous (systemd) install left behind so we can
# do a fresh docker-based deploy. Safe to re-run.
set -euo pipefail

APP_USER="${APP_USER:-luban}"
APP_DIR="/opt/luban-api"
VENV_DIR="/var/lib/luban-api/venv"

echo ">> stop and disable old systemd unit (if any)"
systemctl stop luban-api 2>/dev/null || true
systemctl disable luban-api 2>/dev/null || true
rm -f /etc/systemd/system/luban-api.service
systemctl daemon-reload

echo ">> remove old venv"
rm -rf "$VENV_DIR"
rm -rf "$APP_DIR/.venv" "$APP_DIR/.cache" 2>/dev/null || true

echo ">> revert Caddyfile changes (if any)"
CADDY="/etc/caddy/Caddyfile"
if [ -f "$CADDY" ] && grep -q "/api/\*" "$CADDY"; then
  python3 - <<'PY'
import re, pathlib
p = pathlib.Path("/etc/caddy/Caddyfile")
text = p.read_text()
# remove our 4 added handle blocks
patterns = [
    r"\n\thandle /api/\* \{[^}]*\}",
    r"\n\thandle /admin/assets/\* \{[^}]*\}",
    r"\n\thandle /admin \{[^}]*\}",
    r"\n\thandle /pricing \{[^}]*\}",
]
for pat in patterns:
    text = re.sub(pat, "", text, flags=re.S)
p.write_text(text)
print("Reverted Caddyfile")
PY
  /usr/bin/caddy validate --config "$CADDY" || { echo "Caddy invalid after revert!"; exit 1; }
  pkill -f "caddy run --environ" || true
  sleep 1
  systemctl start caddy
  sleep 1
  systemctl is-active caddy
fi

echo ">> optionally remove app user + DB (kept OFF by default)"
echo "  to do that manually, run on the server:"
echo "    userdel -r $APP_USER"
echo "    PGPASSWORD=... psql -h central-postgres -U central_admin -c 'DROP DATABASE luban; DROP USER luban_api;'"

echo ">> done."
