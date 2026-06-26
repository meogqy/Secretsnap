#!/usr/bin/env bash
# SecretSnap Android QA emulator helper
# Usage: ./Android/scripts/qa-emulator.sh [command]
#
# Commands:
#   start          Boot AVD with camera + fingerprint enrolled
#   permissions    Grant camera permission to the app
#   biometrics     Configure emulator fingerprint (requires adb)
#   intrusion      Trigger a failed unlock via adb (requires app installed)
#   logs           Tail intrusion-related logcat
#   all            start + install debug APK + permissions + biometrics hints

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ANDROID_DIR="${ROOT_DIR}/Android"
APP_ID="com.secretsnap.app"
AVD_NAME="${AVD_NAME:-Pixel_7_API_34}"
APK_PATH="${ANDROID_DIR}/app/build/outputs/apk/play/debug/SecretSnap-2.8.0-play-debug.apk"

log() { printf '==> %s\n' "$*"; }

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "Missing command: $1" >&2; exit 1; }
}

wait_for_device() {
  adb wait-for-device
  boot_completed=""
  until [[ "$boot_completed" == "1" ]]; do
    boot_completed="$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
    sleep 2
  done
}

cmd_start() {
  require_cmd emulator
  require_cmd adb
  log "Starting emulator: ${AVD_NAME}"
  emulator -avd "${AVD_NAME}" -camera-front webcam0 -no-snapshot-save &
  wait_for_device
  log "Emulator ready"
}

cmd_build_install() {
  require_cmd adb
  log "Building and installing debug APK"
  (cd "${ANDROID_DIR}" && ./gradlew :app:assemblePlayDebug)
  adb install -r "${APK_PATH}"
}

cmd_permissions() {
  require_cmd adb
  log "Granting CAMERA permission"
  adb shell pm grant "${APP_ID}" android.permission.CAMERA || true
  adb shell pm grant "${APP_ID}" android.permission.USE_BIOMETRIC || true
  adb shell pm grant "${APP_ID}" android.permission.POST_NOTIFICATIONS || true
}

cmd_biometrics() {
  require_cmd adb
  log "Enrolling test fingerprint (emulator)"
  cat <<'EOF'
To simulate biometric success in the Android Emulator:
  1. Open Settings → Security → Fingerprint (or Extended Controls → Fingerprint)
  2. Add fingerprint "test" using touch sensor simulation
  3. Unlock SecretSnap and tap the fingerprint button

Or via adb (API 28+):
  adb -e emu finger touch 1
Run that command while BiometricPrompt is visible.
EOF
}

cmd_intrusion() {
  require_cmd adb
  log "Intrusion alert manual test steps"
  cat <<EOF
1. Launch app: adb shell monkey -p ${APP_ID} -c android.intent.category.LAUNCHER 1
2. Enable intrusion alert in Settings → Security (or set pref below)
3. Enter wrong password on unlock screen

Optional: enable intrusion alert via shared prefs (debug):
  adb shell run-as ${APP_ID} sh -c 'mkdir -p shared_prefs && cat > shared_prefs/config.xml <<XML
<?xml version="1.0" encoding="utf-8" standalone="yes" ?>
<map>
  <boolean name="securityIntrusionAlertEnabled" value="true" />
</map>
XML'

4. Verify records directory:
  adb shell run-as ${APP_ID} ls files/intrusion_alerts/

5. Pull intrusion index:
  adb exec-out run-as ${APP_ID} cat files/intrusion_alerts/index.json
EOF
}

cmd_logs() {
  require_cmd adb
  adb logcat -c
  adb logcat | rg -i 'Intrusion|IntrusionAlert|CameraX|Biometric|VaultService|Decoy' || true
}

cmd_all() {
  cmd_start
  cmd_build_install
  cmd_permissions
  cmd_biometrics
  cmd_intrusion
}

case "${1:-all}" in
  start) cmd_start ;;
  install) cmd_build_install ;;
  permissions) cmd_permissions ;;
  biometrics) cmd_biometrics ;;
  intrusion) cmd_intrusion ;;
  logs) cmd_logs ;;
  all) cmd_all ;;
  *)
    echo "Unknown command: $1" >&2
    echo "Usage: $0 [start|install|permissions|biometrics|intrusion|logs|all]" >&2
    exit 1
    ;;
esac
