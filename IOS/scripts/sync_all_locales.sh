#!/usr/bin/env bash
# Sync iOS String Catalog translations to all locales, then export to Android.
#
# Prerequisites:
#   - LAOZHANG_API_KEY in repo root .env (see .env.example)
#   - python3 + requests
#
# Usage:
#   ./IOS/scripts/sync_all_locales.sh              # photo picker + import action keys
#   ./IOS/scripts/sync_all_locales.sh --full       # translate all pending keys per locale
#   ./IOS/scripts/sync_all_locales.sh --dry-run    # preview pending keys (ko only)

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

TRANSLATE="python3 IOS/scripts/translate_catalog_llm.py"
EXPORT="python3 IOS/scripts/export_android_strings.py"

# Locales filled by LLM (skip zh-Hans + ja — P0 manual overrides)
LOCALES=(ko de th vi fr es pt-BR ru)

PRIORITY="editSaveTitle,editOverwriteOriginal,editSaveAsNew,editSaving,editSaveFailed,editSavedCopySuffix,privacyMask,privacyMosaic,privacyBlur,privacyDrawHint"
LIMIT=20
BATCH=10

if [[ "${1:-}" == "--dry-run" ]]; then
  $TRANSLATE --locale ko --priority "$PRIORITY" --limit "$LIMIT" --dry-run
  exit 0
fi

if [[ "${1:-}" == "--full" ]]; then
  PRIORITY=""
  LIMIT=500
  BATCH=20
fi

for loc in "${LOCALES[@]}"; do
  echo "=== Translating $loc ==="
  if [[ -n "$PRIORITY" ]]; then
    $TRANSLATE --locale "$loc" --priority "$PRIORITY" --limit "$LIMIT" --batch-size "$BATCH"
  else
    $TRANSLATE --locale "$loc" --limit "$LIMIT" --batch-size "$BATCH"
  fi
done

echo "=== Exporting to Android ==="
$EXPORT

echo "Done."
