#!/usr/bin/env bash
# Pre-deploy build: sync locales → mirror pages → assemble dist/
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> Sync ASO screenshots (locale JPEGs for homepage)"
python3 scripts/sync_aso_screenshots.py

echo "==> Sync locale JSON (fill missing keys from en.json)"
python3 scripts/sync_locales.py

echo "==> Patch i18n.js language list (41 locales)"
python3 scripts/patch_i18n_js.py

echo "==> Mirror HTML pages for locale URL prefixes"
python3 scripts/sync-locale-pages.py

echo "==> Assemble dist/ (deployable static files only)"
rm -rf dist
mkdir -p dist
rsync -a \
  --delete \
  --exclude 'dist/' \
  --exclude 'scripts/' \
  --exclude '.deploy/' \
  --exclude '.env' \
  --exclude '.env.*' \
  --exclude 'README.md' \
  --exclude 'requirements-deploy.txt' \
  --exclude 'vercel.json' \
  --exclude 'mcp.json.example' \
  --exclude 'deploy.sh' \
  --exclude '.gitignore' \
  ./ dist/

echo "==> Build complete: $ROOT/dist ($(find dist -type f | wc -l | tr -d ' ') files)"
