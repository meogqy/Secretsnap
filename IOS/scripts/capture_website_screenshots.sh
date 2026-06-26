#!/usr/bin/env bash
# Capture marketing screenshots for lubanlock.app.
# Requires: Xcode, iPhone 17 Pro Max simulator.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/../website/secretsnap/assets/screenshots"

cd "$ROOT"
xcodegen generate >/dev/null

xcrun simctl uninstall booted com.secretsnap.app 2>/dev/null || true

xcodebuild test \
  -project SecretSnap.xcodeproj \
  -scheme SecretSnap \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' \
  -only-testing:SecretSnapUITests/WebsiteScreenshotTests/testCaptureWebsiteScreenshots

cd "$OUT"
for f in 01-onboarding-privacy 02-intrusion-capture 03-decoy-vault 04-paywall 05-setup-password; do
  if [[ -f "$f.png" ]]; then
    sips -Z 560 "$f.png" --out "web-$f.jpg" -s format jpeg -s formatOptions 82 >/dev/null
    echo "web-$f.jpg"
  fi
done

echo "Done. Screenshots in $OUT"
