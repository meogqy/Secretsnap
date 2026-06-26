#!/usr/bin/env bash
# Clean-state rebuild for SecretSnap (fixes stale DerivedData / missing xcodegen entries).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SCHEME="${SCHEME:-SecretSnap}"
CONFIGURATION="${CONFIGURATION:-Debug}"
DESTINATION="${DESTINATION:-generic/platform=iOS}"

echo "==> [1/5] Regenerate Xcode project (xcodegen)"
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "error: xcodegen not installed (brew install xcodegen)" >&2
  exit 1
fi
xcodegen generate

echo "==> [2/5] Verify Swift sources are indexed in .xcodeproj"
chmod +x scripts/verify_xcodegen_sources.sh
./scripts/verify_xcodegen_sources.sh

echo "==> [3/5] Reset Swift Package Manager resolution cache"
rm -rf SecretSnap.xcodeproj/project.xcworkspace/xcshareddata/swiftpm 2>/dev/null || true
rm -rf "$ROOT/../DerivedData" 2>/dev/null || true
if [[ -d "$HOME/Library/Developer/Xcode/DerivedData" ]]; then
  find "$HOME/Library/Developer/Xcode/DerivedData" -maxdepth 1 -name 'SecretSnap-*' -print -exec rm -rf {} + 2>/dev/null || true
  # Partial checkouts here cause "Missing package product 'RevenueCat'" in Xcode.
  find "$HOME/Library/Developer/Xcode/DerivedData" -maxdepth 3 -type d -name SourcePackages -print -exec rm -rf {} + 2>/dev/null || true
fi

echo "==> [4/5] Resolve package dependencies"
xcodebuild -resolvePackageDependencies \
  -project SecretSnap.xcodeproj \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  | tail -5

echo "==> [5/5] Clean + build ($CONFIGURATION)"
xcodebuild clean build \
  -project SecretSnap.xcodeproj \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination "$DESTINATION" \
  | tail -20

echo ""
echo "Clean build succeeded."
echo "Tip: If Xcode still shows stale 'member not found' errors, quit Xcode and reopen SecretSnap.xcodeproj."
