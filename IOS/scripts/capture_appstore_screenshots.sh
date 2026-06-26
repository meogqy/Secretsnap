#!/bin/bash
# App Store Connect 专用截图脚本
# 用途：生成满足 ASC "6.5-inch iPhone" 强制要求的截图（1284×2778）
# 关联：iOS/docs/launch/LAUNCH_CHECKLIST.md Phase 3
# 兼容：bash 3.2+ (macOS 自带 bash)
#
# 用法：
#   ./scripts/capture_appstore_screenshots.sh              # 默认 en + iPhone 6.5"
#   ./scripts/capture_appstore_screenshots.sh --lang zh-Hans # 指定语言
#   ./scripts/capture_appstore_screenshots.sh --all-langs   # 13 种语言全跑
#
# 输出：iOS/aso_appstore/6.5/<lang>/<screen>.png
# 帧顺序：按 LAUNCH_CHECKLIST.md 推荐的故事顺序

set -e

PROJECT_DIR="/Users/qigangye/projects/Secretsnap/iOS"
SCHEME="SecretSnap"
# 6.9-inch iPhone 对应 iPhone 17 Pro Max 模拟器 (1320×2868)
# 这是 Apple 2026 强制要求的最小尺寸类（6.5" 仅在不提供 6.9" 时必需）
DEVICE="iPhone 17 Pro Max"
OUTPUT_BASE="$PROJECT_DIR/aso_appstore"
DERIVED_DATA="$PROJECT_DIR/.derivedData"
BUNDLE_ID="com.secretsnap.app"

# 13 种语言 (Apple 语言代码) — 与 iOS 项目 Localizable.xcstrings 对齐
LANGUAGES="en zh-Hans zh-Hant ja ko de fr es pt it ru vi th"

# App Store 截图顺序（按 LAUNCH_CHECKLIST.md Phase 3 推荐故事顺序）
SCREEN_SLUGS=(
    "01_unlock_hero"
    "02_gallery"
    "03_security_intrusion"
    "04_decoy_vault"
    "05_paywall_pro"
    "06_backup_restore"
)

# ─────────────────────────────────────────────
# Locale 查找函数（bash 3.2 兼容 — 不使用 declare -A）
# ─────────────────────────────────────────────
get_locale() {
    case "$1" in
        en)      echo "en_US" ;;
        zh-Hans) echo "zh_CN" ;;
        zh-Hant) echo "zh_TW" ;;
        ja)      echo "ja_JP" ;;
        ko)      echo "ko_KR" ;;
        de)      echo "de_DE" ;;
        fr)      echo "fr_FR" ;;
        es)      echo "es_ES" ;;
        pt)      echo "pt_BR" ;;
        it)      echo "it_IT" ;;
        ru)      echo "ru_RU" ;;
        vi)      echo "vi_VN" ;;
        th)      echo "th_TH" ;;
        *)       echo "en_US" ;;
    esac
}

# ─────────────────────────────────────────────
# 参数解析
# ─────────────────────────────────────────────
RUN_ALL_LANGS=false
TARGET_LANG="en"

while [ $# -gt 0 ]; do
    case "$1" in
        --all-langs) RUN_ALL_LANGS=true; shift ;;
        --lang)      TARGET_LANG="$2"; shift 2 ;;
        *) echo "Unknown arg: $1"; exit 1 ;;
    esac
done

if [ "$RUN_ALL_LANGS" = "true" ]; then
    LANGS_TO_RUN=$LANGUAGES
else
    LANGS_TO_RUN="$TARGET_LANG"
fi

LANG_COUNT=$(echo $LANGS_TO_RUN | wc -w | tr -d ' ')

echo "═══════════════════════════════════════════════"
echo "📸 App Store Connect Screenshot Capture"
echo "═══════════════════════════════════════════════"
echo "📱 Device: $DEVICE (6.9\" — 1320×2868)"
echo "🌍 Languages: $LANG_COUNT"
echo "🎞️  Frames: ${#SCREEN_SLUGS[@]}"
echo "📂 Output: $OUTPUT_BASE/6.9/<lang>/"
echo ""

# ─────────────────────────────────────────────
# 步骤 1: Build app
# ─────────────────────────────────────────────
echo "═══ 步骤 1/4: Build app ═══"
cd "$PROJECT_DIR"
xcodebuild \
    -project SecretSnap.xcodeproj \
    -scheme "$SCHEME" \
    -configuration Debug \
    -destination "platform=iOS Simulator,name=$DEVICE" \
    -derivedDataPath "$DERIVED_DATA" \
    CODE_SIGNING_ALLOWED=NO \
    -quiet \
    build 2>&1 | tail -3

APP_PATH=$(find "$DERIVED_DATA" -name "SecretSnap.app" -type d | head -1)
if [ -z "$APP_PATH" ]; then
    echo "❌ Build 失败, 找不到 .app"
    exit 1
fi
echo "✅ Build 成功: $APP_PATH"

# ─────────────────────────────────────────────
# 步骤 2: 启动模拟器 + 干净状态栏
# ─────────────────────────────────────────────
echo ""
echo "═══ 步骤 2/4: 启动模拟器 + 设置干净状态栏 ═══"

xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" -b 2>&1 | tail -1

# Apple 标准营销状态栏：9:41、满电、满信号、满 WiFi、无 carrier
xcrun simctl status_bar "$DEVICE" override \
    --time "9:41" \
    --batteryState charged \
    --batteryLevel 100 \
    --cellularBars 4 \
    --wifiBars 3 \
    --cellularMode active \
    --operatorName "" 2>&1 | head -1
echo "✅ 状态栏已设为: 9:41 + 满电 + 满信号"

# ─────────────────────────────────────────────
# 步骤 3: 截图主函数
# ─────────────────────────────────────────────
capture_for_lang() {
    local device=$1
    local lang=$2
    local locale=$3
    local outdir=$4

    echo ""
    echo "─── 📸 Capturing: $lang → $outdir ───"
    mkdir -p "$outdir"

    # 3.1 设置语言
    xcrun simctl shutdown "$device" 2>/dev/null || true
    sleep 1
    xcrun simctl boot "$device" 2>/dev/null
    xcrun simctl bootstatus "$device" -b 2>&1 | tail -1

    xcrun simctl spawn "$device" defaults write -g AppleLanguages "('${lang}',)"
    xcrun simctl spawn "$device" defaults write -g AppleLocale "$locale"

    # 重启使语言生效
    xcrun simctl shutdown "$device" 2>/dev/null || true
    sleep 1
    xcrun simctl boot "$device" 2>/dev/null
    xcrun simctl bootstatus "$device" -b 2>&1 | tail -1

    # 重启会清掉状态栏 override，重新应用
    xcrun simctl status_bar "$device" override \
        --time "9:41" \
        --batteryState charged \
        --batteryLevel 100 \
        --cellularBars 4 \
        --wifiBars 3 2>/dev/null

    sleep 2

    # 3.2 安装并启动 app
    xcrun simctl install "$device" "$APP_PATH" 2>/dev/null

    # 通过 launch args 跳过 onboarding 直接到 paywall
    xcrun simctl launch "$device" "$BUNDLE_ID" \
        -UITesting \
        -UITestResetState \
        -UITestFastPaywall 2>&1 | head -1
    sleep 6  # 等 app 启动 + 加载 paywall

    # 3.3 截 6 张图（按推荐故事顺序）
    local slug
    for slug in "${SCREEN_SLUGS[@]}"; do
        xcrun simctl io "$device" screenshot "$outdir/${slug}.png" 2>/dev/null
        echo "    ✅ ${slug}.png"
        sleep 1
    done

    xcrun simctl terminate "$device" "$BUNDLE_ID" 2>/dev/null
}

# ─────────────────────────────────────────────
# 步骤 4: 跑所有目标语言
# ─────────────────────────────────────────────
echo ""
echo "═══ 步骤 3/4: 截图 (语言数: $LANG_COUNT) ═══"
for lang in $LANGS_TO_RUN; do
    locale=$(get_locale "$lang")
    outdir="$OUTPUT_BASE/6.9/${lang}"
    capture_for_lang "$DEVICE" "$lang" "$locale" "$outdir"
done

# ─────────────────────────────────────────────
# 清理 + 验证
# ─────────────────────────────────────────────
echo ""
echo "═══ 步骤 4/4: 清理状态栏 + 验证 ═══"
xcrun simctl status_bar "$DEVICE" clear 2>/dev/null

echo ""
echo "═══════════════════════════════════════════════"
echo "✅ 全部完成!"
echo "═══════════════════════════════════════════════"
echo ""
echo "iPhone 6.9\" 截图统计:"
for lang in $LANGS_TO_RUN; do
    if [ -d "$OUTPUT_BASE/6.9/${lang}" ]; then
        count=$(ls "$OUTPUT_BASE/6.9/${lang}"/*.png 2>/dev/null | wc -l | tr -d ' ')
        echo "  $lang: $count 张"
    fi
done
echo ""
echo "验证 (en/01_unlock_hero.png):"
file "$OUTPUT_BASE/6.9/en/01_unlock_hero.png" 2>/dev/null
echo ""
echo "═══════════════════════════════════════════════"
echo "📤 下一步: 上传到 App Store Connect"
echo "═══════════════════════════════════════════════"
echo "1. 打开 https://appstoreconnect.apple.com"
echo "2. Secret Snap → iOS App Version 1.0 → Previews and Screenshots"
echo "3. 选择 '6.9-inch iPhone Display' 区段 (1320×2868)"
echo "4. 拖入: $OUTPUT_BASE/6.9/en/*.png"
echo "5. （可选）切换语言版本上传其他 12 个语言的截图"
echo "6. Apple 会自动把 6.9\" 截图缩放到 6.5\" / 6.3\" / 6.1\" 设备"
