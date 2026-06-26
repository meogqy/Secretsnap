#!/usr/bin/env bash
# Verify every Swift source under SecretSnap/ is listed in the Xcode project.
# Run after `xcodegen generate` when adding new files (e.g. View extensions).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PBXPROJ="$ROOT/SecretSnap.xcodeproj/project.pbxproj"
SRC_ROOT="$ROOT/SecretSnap"

if [[ ! -f "$PBXPROJ" ]]; then
  echo "error: $PBXPROJ not found — run xcodegen generate first" >&2
  exit 1
fi

missing=0
while IFS= read -r swift_file; do
  base="$(basename "$swift_file")"
  if ! grep -q "$base" "$PBXPROJ"; then
    echo "MISSING from project.pbxproj: ${swift_file#$ROOT/}"
    missing=1
  fi
done < <(find "$SRC_ROOT" -name '*.swift' -type f | sort)

if [[ "$missing" -ne 0 ]]; then
  echo "" >&2
  echo "Fix: cd IOS && xcodegen generate" >&2
  exit 1
fi

echo "OK — all SecretSnap Swift sources are indexed in SecretSnap.xcodeproj"
