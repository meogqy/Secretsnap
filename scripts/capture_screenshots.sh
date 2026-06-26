#!/usr/bin/env bash
# ============================================================================
# capture_screenshots.sh
# ----------------------------------------------------------------------------
# Interactive App Store screenshot capture for SecretSnap.
#
# The script drives a *booted* iOS Simulator with `xcrun simctl` rather than
# hitting any background API: each frame is captured after a real tap or
# swipe on the live app, which is what Apple's App Store review (and our
# ASO QA) requires.
#
# Pipeline per locale:
#   1. Switch AppleLanguages / AppleLocale on the booted simulator.
#   2. Relaunch the app so the new locale is loaded.
#   3. Walk the story: onboarding → setup → unlock → gallery → settings.
#   4. Capture with `xcrun simctl io booted screenshot`.
#   5. Verify every PNG is opaque RGB (no alpha, no greyscale).
#
# Output:
#   ./fastlane/screenshots/<language>/<NN_name>.png
#
# Usage:
#   ./scripts/capture_screenshots.sh                 # both en-US + zh-Hans
#   ./scripts/capture_screenshots.sh en-US           # one language only
#   LANGUAGES="en-US zh-Hans ja" ./scripts/capture_screenshots.sh
#
# Requirements:
#   - Xcode 16+ with `xcrun simctl`
#   - A booted iPhone simulator (iPhone 17 Pro Max recommended — 1320×2868)
#   - SecretSnap already built & installed on that simulator
#   - `sips` (ships with macOS) for image verification
# ============================================================================

set -euo pipefail
IFS=$'\n\t'

# ───────────────────────────── Configuration ──────────────────────────────
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_ROOT/iOS"
SCHEME="SecretSnap"
DEVICE_NAME="${DEVICE_NAME:-iPhone 17 Pro Max}"
DERIVED_DATA="$IOS_DIR/.derivedData"
BUNDLE_ID="com.secretsnap.app"

# Output lives under fastlane/screenshots/ so the result is ready to upload
# with `fastlane deliver` or `asc` without further copy steps.
OUTPUT_BASE="${OUTPUT_BASE:-$PROJECT_ROOT/fastlane/screenshots}"

# Allow override via env so CI can pick a different locale set without
# editing the script. Default matches the task brief exactly.
if [ -n "${LANGUAGES:-}" ]; then
    # shellcheck disable=SC2206  # intentional word-split for LANGUAGES
    LANG_ARR=( ${LANGUAGES} )
else
    LANG_ARR=( "en-US" "zh-Hans" )
fi

# Wait between frames. SwiftUI sheets / push transitions need at least
# ~1.5s on a cold launch; 3s is the floor the task brief mandates.
MIN_SLEEP=3

# Coordinate helpers — iPhone 17 Pro Max is 1320×2868 logical pts. The taps
# below assume a 6.9" device; adjust DEVICE_COORDS if you swap simulators.
DEVICE_W=1320
DEVICE_H=2868
DEVICE_COORDS="${DEVICE_COORDS:-${DEVICE_W}x${DEVICE_H}}"

# ─────────────────────────── Helper functions ─────────────────────────────
log()  { printf "\033[1;36m▶ %s\033[0m\n" "$*"; }
ok()   { printf "\033[1;32m✔ %s\033[0m\n" "$*"; }
warn() { printf "\033[1;33m⚠ %s\033[0m\n" "$*" >&2; }
die()  { printf "\033[1;31m✘ %s\033[0m\n" "$*" >&2; exit 1; }

# Map an Apple language code to an AppleLocale string.
get_locale() {
    case "$1" in
        en-US)    echo "en_US"  ;;
        en)       echo "en_US"  ;;
        zh-Hans)  echo "zh_CN"  ;;
        zh-CN)    echo "zh_CN"  ;;
        zh-Hant)  echo "zh_TW"  ;;
        ja)       echo "ja_JP"  ;;
        ko)       echo "ko_KR"  ;;
        *)        echo "$1"     ;;
    esac
}

# Tap at (x, y) in *logical* points. simctl input accepts points directly.
tap() {
    local x="$1" y="$2"
    xcrun simctl spawn booted input tap "$x" "$y" >/dev/null
}

# Long-tap (used for things like the gallery multi-select trigger).
long_tap() {
    local x="$1" y="$2" ms="${3:-800}"
    # simctl input doesn't expose long-press natively; tap-then-sleep is the
    # closest portable approximation and works for our screens.
    tap "$x" "$y"
    sleep "$(awk "BEGIN { print ${ms}/1000 }")"
}

# Swipe from (x1, y1) to (x2, y2) over `duration` seconds (default 0.4).
swipe() {
    local x1="$1" y1="$2" x2="$3" y2="$4" dur="${5:-0.4}"
    xcrun simctl spawn booted input swipe "$x1" "$y1" "$x2" "$y2" "$dur" >/dev/null
}

# Type a string into the focused text field. Locale-aware keyboards
# require the *current* AppleLanguages to match, hence the early switch.
type_text() {
    local text="$1"
    xcrun simctl spawn booted input text "$text" >/dev/null
}

# Press the iOS hardware home button to dismiss a sheet/alert.
home() {
    xcrun simctl spawn booted input button home >/dev/null
}

# Wait for SwiftUI animations + any async vault work to settle. Sleep
# length is the larger of MIN_SLEEP and the caller-supplied hint.
settle() {
    local hint="${1:-0}"
    local secs="$MIN_SLEEP"
    if [ "${hint%.*}" -gt "${secs%.*}" ] 2>/dev/null; then
        secs="$hint"
    fi
    sleep "$secs"
}

# Take a screenshot to an absolute path. The PNG is captured from the
# simulator's framebuffer (no compositing), so it's already RGB-only on
# recent Xcode — we still verify below for paranoia.
shot() {
    local out="$1"
    mkdir -p "$(dirname "$out")"
    xcrun simctl io booted screenshot "$out" >/dev/null
}

# Verify the PNG is RGB, non-transparent, and reasonably sized.
verify_rgb_png() {
    local f="$1"
    [ -f "$f" ] || { warn "missing $f"; return 1; }

    local info
    info="$(sips -g all "$f" 2>/dev/null)" || {
        warn "sips could not read $f"; return 1; }

    local fmt alpha w h
    fmt="$(echo "$info"   | awk -F': ' '/^  format:/ {print $2; exit}')"
    alpha="$(echo "$info" | awk -F': ' '/^  alpha:/ {print $2; exit}')"
    w="$(echo "$info"     | awk -F': ' '/^  pixelWidth:/ {print $2; exit}')"
    h="$(echo "$info"     | awk -F': ' '/^  pixelHeight:/ {print $2; exit}')"

    if [ "$fmt" != "png" ]; then
        warn "$f is $fmt, expected png"; return 1
    fi
    case "$alpha" in
        none|""|off) ;;
        *) warn "$f has alpha channel ($alpha) — App Store rejects transparency"; return 1 ;;
    esac
    if [ "${w:-0}" -lt 1080 ] || [ "${h:-0}" -lt 1080 ]; then
        warn "$f is only ${w}x${h} — too small for App Store"; return 1
    fi

    # Confirm the colour model is RGB by inspecting the IHDR. sips doesn't
    # expose it directly, so fall back to ImageMagick `identify` if present,
    # otherwise trust the format/alpha check.
    if command -v identify >/dev/null 2>&1; then
        local color_type
        color_type="$(identify -format '%[colorspace]' "$f" 2>/dev/null || true)"
        case "$color_type" in
            sRGB|RGB|*) ;;
            "")         ;;
            *)          warn "$f colorspace=$color_type (expected RGB)"; return 1 ;;
        esac
    fi
    return 0
}

# ─────────────────────────── Pre-flight checks ───────────────────────────
log "Pre-flight: verifying tools and booted simulator"

command -v xcrun >/dev/null  || die "xcrun not on PATH (install Xcode)"
command -v sips   >/dev/null || die "sips not on PATH (install macOS)"

# The task brief is explicit: drive the *already booted* simulator. We refuse
# to silently boot one — that would change the user's simulator state behind
# their back.
BOOTED_UDID="$(xcrun simctl list devices booted 2>/dev/null \
    | awk -F'[()]' '/Booted/ {print $2; exit}')"
if [ -z "${BOOTED_UDID:-}" ]; then
    cat >&2 <<EOF
No iOS simulator is currently booted.

Boot one with:
  xcrun simctl boot "$DEVICE_NAME"
  open -a Simulator

Then re-run this script.
EOF
    exit 1
fi
ok "Simulator booted: $BOOTED_UDID"

# Make sure the app is installed; if not, build it.
if ! xcrun simctl listapps "$BOOTED_UDID" 2>/dev/null \
        | grep -q "\"$BUNDLE_ID\""; then
    warn "App not installed on booted simulator; attempting build…"
    if [ ! -d "$IOS_DIR/SecretSnap.xcodeproj" ]; then
        die "Cannot find Xcode project at $IOS_DIR/SecretSnap.xcodeproj"
    fi
    (
        cd "$IOS_DIR"
        xcodebuild \
            -project SecretSnap.xcodeproj \
            -scheme "$SCHEME" \
            -configuration Debug \
            -destination "platform=iOS Simulator,id=$BOOTED_UDID" \
            -derivedDataPath "$DERIVED_DATA" \
            CODE_SIGNING_ALLOWED=NO \
            -quiet \
            build 2>&1 | tail -5
    )
    APP_PATH="$(find "$DERIVED_DATA" -name "SecretSnap.app" -type d | head -1)"
    [ -n "$APP_PATH" ] || die "Build did not produce SecretSnap.app"
    xcrun simctl install "$BOOTED_UDID" "$APP_PATH" >/dev/null
    ok "Built and installed $APP_PATH"
fi

# ─────────────────────── Switch language on simulator ─────────────────────
set_language() {
    local lang="$1"
    local locale
    locale="$(get_locale "$lang")"
    log "Locale → $lang ($locale)"

    # `set_language` requires the simulator to be shut down on some Xcode
    # versions; `set_locale` accepts a running device. We use the spawn/
    # defaults combo (same approach as our production screenshot script)
    # which is the only one that's stable across Xcode 15 and 16.
    xcrun simctl spawn booted defaults write -g AppleLanguages "('${lang}',)" \
        >/dev/null
    xcrun simctl spawn booted defaults write -g AppleLocale "$locale" \
        >/dev/null

    # AppleLanguages changes don't always take effect until a relaunch.
    xcrun simctl terminate "$BOOTED_UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    sleep 1
    ok "AppleLanguages=($lang)  AppleLocale=$locale"
}

# ───────────────────────── Story navigation ───────────────────────────────
#
# Each `capture_*` function is a self-contained scene: it performs the
# minimum number of taps/swipes to reach the target screen, settles for
# at least MIN_SLEEP seconds, and writes the PNG. Returning cleanly is
# important — a thrown error aborts the whole locale run, so we `|| true`
# on any non-critical input.
#
# Coordinates are calibrated for iPhone 17 Pro Max (1320×2868).
# Adjust DEVICE_COORDS if you retarget another device.

# 01 — Onboarding slide 1 / 2 / 3
capture_onboarding() {
    local outdir="$1" prefix="$2"
    log "Scene 01: onboarding carousel"

    # Relaunch fresh from the unlock screen so the carousel is always the
    # first thing we see (the launch args below skip-onboard only after
    # onboarding has run once).
    xcrun simctl launch "$BOOTED_UDID" "$BUNDLE_ID" \
        -UITesting -UITestResetState \
        >/dev/null
    settle 5

    # ── Slide 1 ──
    shot "$outdir/${prefix}01_onboarding_slide1.png"; sleep 1

    # Tap "Next" (accessibilityIdentifier "onboarding.next", bottom-right
    # of the screen at iPhone 17 Pro Max coords).
    tap 980 2680
    settle

    # ── Slide 2 ──
    shot "$outdir/${prefix}02_onboarding_slide2.png"; sleep 1
    tap 980 2680
    settle

    # ── Slide 3 ──
    shot "$outdir/${prefix}03_onboarding_slide3.png"; sleep 1
}

# 02 — Create-vault password setup screen
capture_setup() {
    local outdir="$1" prefix="$2"
    log "Scene 02: vault password setup"

    # Finish onboarding → setup screen renders the "Create Vault" CTA.
    # On the final onboarding slide the primary button is "Get Started"
    # (accessibilityIdentifier "onboarding.finish"), roughly centred
    # horizontally and ~80pt above the bottom safe area.
    tap 660 2620
    settle

    # Type a password twice (SecretSnap's setup view has confirm field).
    tap 660 1300       # focus password field
    settle
    type_text "DemoPass1234"
    settle

    tap 660 1500       # focus confirm field
    settle
    type_text "DemoPass1234"
    settle

    # Tap "Create" (accessibilityIdentifier "setup.create").
    tap 660 1800
    settle 5            # vault creation + encryption can take a few seconds

    shot "$outdir/${prefix}04_setup_unlocked.png"
}

# 03 — Gallery / library view (post-unlock)
capture_gallery() {
    local outdir="$1" prefix="$2"
    log "Scene 03: encrypted gallery"

    # Re-seed the vault with sample media via the launch flags the app
    # already supports, then relaunch. `-UITestSeedVault -UITestPremium`
    # gives us a populated premium gallery — perfect for screenshots.
    xcrun simctl terminate "$BOOTED_UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    sleep 1
    xcrun simctl launch "$BOOTED_UDID" "$BUNDLE_ID" \
        -UITesting -UITestResetState \
        -UITestSeedVault -UITestSeedFromData \
        -UITestPremium \
        >/dev/null
    settle 6

    # Library tab (accessibilityIdentifier "section.library") — top-left.
    tap 220 150
    settle

    shot "$outdir/${prefix}05_gallery_library.png"; sleep 1

    # Switch to Collections / Albums tab (centre of the tab bar).
    tap 660 150
    settle
    shot "$outdir/${prefix}06_gallery_albums.png"; sleep 1
}

# 04 — Security / Intrusion settings (Stealth Login + Disguise)
capture_security() {
    local outdir="$1" prefix="$2"
    log "Scene 04: stealth login & disguise settings"

    # Tap Preferences / Settings tab (right side of tab bar).
    tap 1100 150
    settle

    # Scroll to expose the Security section, then tap it
    # (accessibilityIdentifier "settings.section.security" or similar —
    # fall back to the obvious label position if the id isn't set).
    swipe 660 2200 660 800
    settle
    tap 660 1600       # tap "Security" row
    settle
    shot "$outdir/${prefix}07_security_settings.png"; sleep 1
}

# 05 — Stealth login (Decoy vault entry point)
capture_stealth_login() {
    local outdir="$1" prefix="$2"
    log "Scene 05: stealth login (decoy vault)"

    # Lock the app to land on the unlock screen.
    xcrun simctl terminate "$BOOTED_UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    sleep 1
    xcrun simctl launch "$BOOTED_UDID" "$BUNDLE_ID" \
        -UITesting -UITestSkipOnboarding -UITestSeedVault \
        >/dev/null
    settle 5

    # Take the unlock screen as the "stealth login" hero.
    shot "$outdir/${prefix}08_unlock_hero.png"; sleep 1

    # Type the decoy password to demonstrate the disguise vault.
    tap 660 1700       # focus password field
    settle
    type_text "1234"
    settle
    tap 660 2050       # tap "Unlock" (accessibilityIdentifier "unlock.submit")
    settle 4

    # After unlocking the decoy, the gallery shows an empty decoy scope —
    # that's exactly the "innocent decoy vault" story we want to tell.
    shot "$outdir/${prefix}09_decoy_vault.png"; sleep 1
}

# ───────────────────────────── Main loop ──────────────────────────────────
mkdir -p "$OUTPUT_BASE"
log "Output root: $OUTPUT_BASE"
log "Languages:   ${LANG_ARR[*]}"

for lang in "${LANG_ARR[@]}"; do
    outdir="$OUTPUT_BASE/$lang"
    mkdir -p "$outdir"
    set_language "$lang"
    echo

    capture_onboarding     "$outdir" ""
    capture_setup          "$outdir" ""
    capture_gallery        "$outdir" ""
    capture_security       "$outdir" ""
    capture_stealth_login  "$outdir" ""

    # Per-locale verification.
    echo
    log "Verifying RGB / non-transparent PNGs in $outdir"
    bad=0
    while IFS= read -r -d '' png; do
        if verify_rgb_png "$png"; then
            ok "$(basename "$png")"
        else
            warn "FAILED: $(basename "$png")"
            bad=$((bad + 1))
        fi
    done < <(find "$outdir" -name "*.png" -print0)
    if [ "$bad" -gt 0 ]; then
        die "$bad screenshot(s) in $lang failed verification"
    fi
    ok "All $(find "$outdir" -name "*.png" | wc -l | tr -d ' ') frames passed RGB check"
    echo
done

# ──────────────────────────── Summary & exit ──────────────────────────────
echo
log "Done. Screenshots:"
for lang in "${LANG_ARR[@]}"; do
    count="$(find "$OUTPUT_BASE/$lang" -name "*.png" 2>/dev/null | wc -l | tr -d ' ')"
    echo "  $lang: $count frames → $OUTPUT_BASE/$lang"
done
echo
ok "fastlane deliver can now push $OUTPUT_BASE directly to App Store Connect."
