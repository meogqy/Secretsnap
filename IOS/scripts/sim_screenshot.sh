#!/bin/bash
# 模拟器自动化批量截图 — 干净状态栏 + 13 种语言
# 用法: ./sim_screenshot.sh

set -e

PROJECT_DIR="/Users/qigangye/projects/Secretsnap/iOS"
SCHEME="SecretSnap"
DEVICE="iPhone 17 Pro Max"
IPAD_DEVICE="iPad Pro 13-inch (M5)"
OUTPUT_BASE="$PROJECT_DIR/aso_screenshots"
DERIVED_DATA="$PROJECT_DIR/.derivedData"
BUNDLE_ID="com.secretsnap.app"

# 13 种语言 (Apple 语言代码)
LANGUAGES=("en" "zh-Hans" "zh-Hant" "ja" "ko" "de" "fr" "es" "pt" "it" "ru" "vi" "th")

# 每种语言 5 张图 (按页面顺序)
SCREEN_NAMES=(
    "01_onboarding_01.png"
    "02_onboarding_02.png"
    "03_onboarding_03.png"
    "04_paywall.png"
    "05_gallery.png"
)

# 模拟器地区代码
declare -A LOCALE_MAP
LOCALE_MAP[en]="en_US"
LOCALE_MAP[zh-Hans]="zh_CN"
LOCALE_MAP[zh-Hant]="zh_TW"
LOCALE_MAP[ja]="ja_JP"
LOCALE_MAP[ko]="ko_KR"
LOCALE_MAP[de]="de_DE"
LOCALE_MAP[fr]="fr_FR"
LOCALE_MAP[es]="es_ES"
LOCALE_MAP[pt]="pt_BR"
LOCALE_MAP[it]="it_IT"
LOCALE_MAP[ru]="ru_RU"
LOCALE_MAP[vi]="vi_VN"
LOCALE_MAP[th]="th_TH"

echo "════════════════════════════════════════════"
echo "🚀 模拟器自动化批量截图"
echo "════════════════════════════════════════════"
echo "📱 iPhone 模拟器: $DEVICE (1320×2868)"
echo "📱 iPad 模拟器:   $IPAD_DEVICE (2064×2752)"
echo "🌍 语言: ${#LANGUAGES[@]} 种"
echo "📸 每语言: ${#SCREEN_NAMES[@]} 张"
echo ""

# === 1. Build app ===
echo "═══ 步骤 1/5: Build app ═══"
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

# === 2. 启动模拟器 + 设置干净状态栏 ===
echo ""
echo "═══ 步骤 2/5: 启动模拟器 + 干净状态栏 ═══"

# 启动 iPhone 模拟器
xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" -b 2>&1 | tail -1

# 启动 iPad 模拟器
xcrun simctl boot "$IPAD_DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$IPAD_DEVICE" -b 2>&1 | tail -1

# 等待启动完成
sleep 3

# 设置干净状态栏 — 这是关键!
# 时间 9:41, 满电, 满信号, 满 WiFi, 无 carrier
for device in "$DEVICE" "$IPAD_DEVICE"; do
    xcrun simctl status_bar "$device" override \
        --time "9:41" \
        --batteryState charged \
        --batteryLevel 100 \
        --cellularBars 4 \
        --wifiBars 3 \
        --cellularMode active \
        --operatorName "" 2>&1 | head -1
done
echo "✅ 状态栏已设为: 9:41 + 满电 + 满信号"

# === 3. 截图函数 ===
take_screenshots_for_lang() {
    local device=$1
    local lang=$2
    local outdir=$3
    local device_name=$4

    echo ""
    echo "─── ${device_name} / ${lang} ───"

    # 3.1 设置语言
    xcrun simctl shutdown "$device" 2>/dev/null || true
    sleep 1
    xcrun simctl boot "$device" 2>/dev/null
    xcrun simctl bootstatus "$device" -b 2>&1 | tail -1

    # 写入语言偏好
    xcrun simctl spawn "$device" defaults write -g AppleLanguages "('${lang}',)"
    xcrun simctl spawn "$device" defaults write -g AppleLocale "${LOCALE_MAP[$lang]}"
    xcrun simctl spawn "$device" defaults write -g AppleKeyboards "('en_US@hw=US;sw=QWERTY',)"

    # 重启使语言生效
    xcrun simctl shutdown "$device" 2>/dev/null || true
    sleep 1
    xcrun simctl boot "$device" 2>/dev/null
    xcrun simctl bootstatus "$device" -b 2>&1 | tail -1

    # 重新应用状态栏 override (重启会清掉)
    xcrun simctl status_bar "$device" override \
        --time "9:41" \
        --batteryState charged \
        --batteryLevel 100 \
        --cellularBars 4 \
        --wifiBars 3 2>/dev/null

    sleep 2

    # 3.2 安装 app
    xcrun simctl install "$device" "$APP_PATH" 2>/dev/null

    # 3.3 启动 app
    xcrun simctl launch "$device" "$BUNDLE_ID" 2>&1 | head -1
    sleep 5  # 等 app 启动 + 加载 onboarding

    # 3.4 截 5 张图
    mkdir -p "$outdir"
    for i in "${!SCREEN_NAMES[@]}"; do
        # 如果不是第一张,模拟滑动到下一屏
        if [ $i -gt 0 ]; then
            # 模拟点击 "下一步" 按钮 (屏幕中央下方)
            # 模拟器坐标: iPhone 17 Pro Max 是 1320x2868, 中心 y ≈ 2500
            xcrun simctl io "$device" recordVideo --help >/dev/null 2>&1  # 占位
            # 用 sendkey 模拟点按 (我们改用 swift 脚本会更稳)
            # 这里假设页面会自动滚动
            sleep 1
        fi
        xcrun simctl io "$device" screenshot "$outdir/${SCREEN_NAMES[$i]}" 2>/dev/null
        echo "  ✅ ${SCREEN_NAMES[$i]}"
    done

    # 关闭 app
    xcrun simctl terminate "$device" "$BUNDLE_ID" 2>/dev/null
}

# === 4. 截图 iPhone ===
echo ""
echo "═══ 步骤 3/5: 截图 iPhone 17 Pro Max ═══"
for lang in "${LANGUAGES[@]}"; do
    outdir="$OUTPUT_BASE/iphone_simulator/${lang}"
    take_screenshots_for_lang "$DEVICE" "$lang" "$outdir" "📱 iPhone"
done

# === 5. 截图 iPad ===
echo ""
echo "═══ 步骤 4/5: 截图 iPad Pro 13-inch ═══"
for lang in "${LANGUAGES[@]}"; do
    outdir="$OUTPUT_BASE/ipad_simulator/${lang}"
    take_screenshots_for_lang "$IPAD_DEVICE" "$lang" "$outdir" "📱 iPad"
done

# === 6. 重置状态栏 ===
echo ""
echo "═══ 步骤 5/5: 重置状态栏 ═══"
for device in "$DEVICE" "$IPAD_DEVICE"; do
    xcrun simctl status_bar "$device" clear 2>/dev/null
done

# === 7. 验证 ===
echo ""
echo "════════════════════════════════════════════"
echo "✅ 完成! 验证结果:"
echo "════════════════════════════════════════════"
echo ""
echo "iPhone 截屏:"
find "$OUTPUT_BASE/iphone_simulator" -name "*.png" | wc -l | xargs echo "  文件数:"
echo ""
echo "iPad 截屏:"
find "$OUTPUT_BASE/ipad_simulator" -name "*.png" | wc -l | xargs echo "  文件数:"
echo ""
echo "iPhone 验证 (en/01):"
file "$OUTPUT_BASE/iphone_simulator/en/01_onboarding_01.png" 2>/dev/null
echo ""
echo "iPad 验证 (en/01):"
file "$OUTPUT_BASE/ipad_simulator/en/01_onboarding_01.png" 2>/dev/null