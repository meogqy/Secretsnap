#!/usr/bin/env bash
# Initialise a fresh PostgreSQL database for Luban Platform.
# Idempotent: safe to re-run on an existing instance.
set -euo pipefail

DB_NAME="${DB_NAME:-luban}"
DB_USER="${DB_USER:-luban_api}"
DB_PASS="${DB_PASS:-luban_api}"

echo ">> Creating role $DB_USER (if missing)..."
sudo -u postgres psql -tAc \
  "SELECT 1 FROM pg_roles WHERE rolname='$DB_USER'" | grep -q 1 || \
  sudo -u postgres psql -c \
  "CREATE USER $DB_USER WITH PASSWORD '$DB_PASS' CREATEDB;"

echo ">> Creating database $DB_NAME (if missing)..."
sudo -u postgres psql -tAc \
  "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" | grep -q 1 || \
  sudo -u postgres createdb -O "$DB_USER" "$DB_NAME"

echo ">> Running alembic migrations..."
cd "$(dirname "$0")/.."
uv run alembic upgrade head

echo "✓ Done."
