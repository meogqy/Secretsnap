#!/usr/bin/env bash
# Idempotent deploy: build dist/ → rsync over SSH → verify i18n on live site.
#
# Prerequisites:
#   1. Copy .env.example → .env and set DEPLOY_HOST (never commit .env)
#   2. SSH key auth: ssh-copy-id root@YOUR_HOST
#
# Usage:
#   ./deploy.sh
#   ./deploy.sh --skip-verify
#   DEPLOY_HOST=139.180.136.197 ./deploy.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
SKIP_VERIFY=0

for arg in "$@"; do
  case "$arg" in
    --skip-verify) SKIP_VERIFY=1 ;;
    -h|--help)
      echo "Usage: ./deploy.sh [--skip-verify]"
      echo "Loads $ROOT/.env for DEPLOY_HOST, DEPLOY_USER, DEPLOY_PATH, DEPLOY_BASE_URL"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

# Load git-ignored local config (no passwords — SSH keys only)
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

DEPLOY_HOST="${DEPLOY_HOST:-}"
DEPLOY_USER="${DEPLOY_USER:-root}"
DEPLOY_PATH="${DEPLOY_PATH:-/home/infrastructure/secretsnap.lubanlock.app}"
DEPLOY_BASE_URL="${DEPLOY_BASE_URL:-https://secretsnap.lubanlock.app}"
SSH_IDENTITY="${SSH_IDENTITY:-}"

if [[ -z "$DEPLOY_HOST" ]]; then
  echo "ERROR: DEPLOY_HOST is not set." >&2
  echo "Copy .env.example to .env and set DEPLOY_HOST=your.server.ip" >&2
  exit 1
fi

echo "==> Build static site"
bash scripts/build_site.sh

if [[ ! -d "$ROOT/dist" ]]; then
  echo "ERROR: dist/ missing after build" >&2
  exit 1
fi

SSH_OPTS=(-o BatchMode=yes -o StrictHostKeyChecking=accept-new)
if [[ -n "$SSH_IDENTITY" ]]; then
  SSH_OPTS+=(-i "$SSH_IDENTITY")
fi

DEST="${DEPLOY_USER}@${DEPLOY_HOST}:${DEPLOY_PATH}/"
echo "==> Rsync dist/ → ${DEST}"
rsync -avz --delete \
  -e "ssh ${SSH_OPTS[*]}" \
  "$ROOT/dist/" \
  "$DEST"

echo "==> Deployed $(find dist -type f | wc -l | tr -d ' ') files to ${DEPLOY_HOST}:${DEPLOY_PATH}"

if [[ "$SKIP_VERIFY" -eq 0 ]]; then
  echo "==> Verify deployment (${DEPLOY_BASE_URL})"
  sleep 2
  python3 scripts/verify_deployment.py --base-url "$DEPLOY_BASE_URL" --mode both
else
  echo "==> Skipped verification (--skip-verify)"
fi

echo "==> Done."
