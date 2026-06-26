#!/usr/bin/env bash
# Fix "build.db: database is locked" and "Missing package product 'RevenueCat'".
# Quit Xcode before running. Safe when no xcodebuild process is active.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SCHEME="${SCHEME:-SecretSnap}"

if pgrep -x xcodebuild >/dev/null 2>&1; then
  echo "error: xcodebuild is still running. Wait for it to finish or quit Xcode, then retry." >&2
  exit 1
fi

echo "==> Clearing stale DerivedData build database (SecretSnap-*)"
if [[ -d "$HOME/Library/Developer/Xcode/DerivedData" ]]; then
  while IFS= read -r dd; do
    rm -rf "$dd/Build/Intermediates.noindex" "$dd/Build" 2>/dev/null || true
    rm -rf "$dd/SourcePackages" 2>/dev/null || true
  done < <(find "$HOME/Library/Developer/Xcode/DerivedData" -maxdepth 1 -name 'SecretSnap-*' -type d)
fi

echo "==> Resolving Swift packages"
xcodebuild -resolvePackageDependencies \
  -project SecretSnap.xcodeproj \
  -scheme "$SCHEME" \
  | tail -6

echo ""
echo "Done. Reopen SecretSnap.xcodeproj in Xcode and build (⌘B)."
echo "If errors persist: Product → Clean Build Folder, then File → Packages → Reset Package Caches."
