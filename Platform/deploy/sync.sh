#!/usr/bin/env bash
# Sync local Platform/ to the server. Run from the repo root.
#
#   ./Platform/deploy/sync.sh
#
# Requires sshpass + a working SSH key (or set SSHPASS=... in env).
set -euo pipefail

SERVER="${SERVER:-root@211.149.133.111}"
PORT="${PORT:-22000}"
SSHPASS="${SSHPASS:-aYrVhrq30StjEZ4l}"
REMOTE_DIR="${REMOTE_DIR:-/opt/luban-api}"

HERE="$(cd "$(dirname "$0")" && pwd)"

# rsync the Platform/ tree (excluding local-only noise). macOS ships
# openrsync which doesn't support --chown, so we chown on the server
# after the transfer.
sshpass -e rsync -avz --delete \
  --exclude='.venv' --exclude='__pycache__' --exclude='*.pyc' \
  --exclude='.pytest_cache' --exclude='.mypy_cache' --exclude='.ruff_cache' \
  --exclude='.env' --exclude='htmlcov' --exclude='.coverage' \
  --exclude='.cache' \
  -e "ssh -o StrictHostKeyChecking=no -p $PORT" \
  "$HERE/../" "${SERVER}:${REMOTE_DIR}/"

# Fix ownership on the server (the rsync'd files have my local uid 501,
# but the unprivileged app user 'luban' needs to own them).
sshpass -e ssh -o StrictHostKeyChecking=no -p "$PORT" "$SERVER" \
  "chown -R luban:luban '$REMOTE_DIR'"

echo
echo "Synced to ${SERVER}:${REMOTE_DIR}"
echo "Now run on the server:"
echo "  ssh -p $PORT ${SERVER} 'cd $REMOTE_DIR && sudo bash deploy/install.sh'"
