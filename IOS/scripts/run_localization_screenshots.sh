#!/usr/bin/env bash
# Capture localized screenshots for all 12 shipped languages.
#
# Usage:
#   ./IOS/scripts/run_localization_screenshots.sh
#   L10N_SCREENSHOT_DIR=~/Desktop/L10nReview ./IOS/scripts/run_localization_screenshots.sh
#   L10N_SCREENSHOT_LOCALES=de,ja,zh-Hans ./IOS/scripts/run_localization_screenshots.sh
#   ./IOS/scripts/run_localization_screenshots.sh --vision   # include OCR validation
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="SecretSnap"
PROJECT="$ROOT/SecretSnap.xcodeproj"
DESTINATION="${L10N_SIM_DEST:-platform=iOS Simulator,name=iPhone 17}"
OUTPUT_DIR="${L10N_SCREENSHOT_DIR:-$ROOT/DerivedData/Regression/L10nScreenshots}"
LOCALES="${L10N_SCREENSHOT_LOCALES:-all 12}"

MODE="${L10N_SCREENSHOT_MODE:-full}"
if [[ "${1:-}" == "--aso-only" ]]; then
  MODE="aso"
  shift
fi

export L10N_SCREENSHOT_DIR="$OUTPUT_DIR"

if [[ "$MODE" == "aso" ]]; then
  TESTS=(
    "SecretSnapUITests/LocalizationScreenshotUITests/testCaptureASOStoreScreenshots"
  )
else
  TESTS=(
    "SecretSnapUITests/LocalizationScreenshotUITests/testCaptureCoreLocalizedScreenshots"
  )
fi

if [[ "${1:-}" == "--vision" ]] || [[ "${L10N_RUN_VISION:-}" == "1" ]]; then
  TESTS+=("SecretSnapUITests/LocalizationScreenshotUITests/testValidateScreenshotScriptsWithVision")
fi

ONLY=""
for t in "${TESTS[@]}"; do
  ONLY+="-only-testing:$t "
done

echo "→ Destination: $DESTINATION"
echo "→ Locales:     $LOCALES"
echo "→ Mode:        $MODE"
echo "→ Output:      $OUTPUT_DIR"
echo "→ Tests:       ${TESTS[*]}"

xcodebuild test \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -destination "$DESTINATION" \
  $ONLY

echo "✓ Screenshots saved under $OUTPUT_DIR"
