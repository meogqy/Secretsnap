#!/usr/bin/env bash
# Run SecretSnap unit + UI functional tests on the iOS Simulator.
set -euo pipefail
cd "$(dirname "$0")/.."

SIMULATOR="${SIMULATOR:-iPhone 17 Pro Max}"

echo "== Unit tests =="
xcodebuild test \
  -project SecretSnap.xcodeproj \
  -scheme SecretSnap \
  -destination "platform=iOS Simulator,name=${SIMULATOR}" \
  -only-testing:SecretSnapTests \
  | xcbeautify 2>/dev/null || cat

echo "== UI functional tests =="
xcodebuild test \
  -project SecretSnap.xcodeproj \
  -scheme SecretSnap \
  -destination "platform=iOS Simulator,name=${SIMULATOR}" \
  -only-testing:SecretSnapUITests/FunctionalUITests \
  | xcbeautify 2>/dev/null || cat

echo "All simulator tests finished."
