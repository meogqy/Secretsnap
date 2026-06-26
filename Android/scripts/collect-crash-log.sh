#!/usr/bin/env bash
# Collect Android crash logs after reproducing an issue.
# Usage: ./Android/scripts/collect-crash-log.sh [output-file]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUTPUT="${1:-$ROOT/android-crash-$(date +%Y%m%d-%H%M%S).log}"

if ! command -v adb >/dev/null 2>&1; then
  echo "adb not found. Install Android platform-tools and add adb to PATH."
  echo "macOS: brew install android-platform-tools"
  exit 1
fi

DEVICES="$(adb devices | awk 'NR>1 && $2=="device" { print $1 }')"
if [ -z "$DEVICES" ]; then
  echo "No Android device detected."
  echo "1. Enable Developer options + USB debugging on the phone"
  echo "2. Connect via USB (or wireless debugging) and accept the trust prompt"
  echo "3. Run: adb devices"
  exit 1
fi

echo "Device: $(echo "$DEVICES" | head -1)"
echo "Clearing old logcat buffer..."
adb logcat -c

cat <<'EOF'

Next steps:
  1. On the phone, reproduce the crash (e.g. take a photo and tap save).
  2. Come back here and press Enter.

EOF
read -r _

echo "Saving log to: $OUTPUT"
{
  echo "=== device ==="
  adb shell getprop ro.product.model || true
  adb shell getprop ro.build.version.release || true
  echo
  echo "=== crash / error log (filtered) ==="
  adb logcat -d -v threadtime | grep -Ei "AndroidRuntime|FATAL EXCEPTION|secretsnap|Vault is locked|OutOfMemory" || true
  echo
  echo "=== last 400 lines (full) ==="
  adb logcat -d -t 400 -v threadtime
} > "$OUTPUT"

echo "Done. Send this file if you need help debugging:"
echo "  $OUTPUT"
