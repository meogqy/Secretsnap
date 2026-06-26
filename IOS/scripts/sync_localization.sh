#!/usr/bin/env bash
# Sync iOS String Catalog ↔ Android ↔ master CSV (see docs/localization/README.md)
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/sync_localization_catalog.py "$@"
