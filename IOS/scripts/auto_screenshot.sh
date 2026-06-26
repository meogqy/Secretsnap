#!/bin/bash
# 自动用 Xcode 模拟器批量截图
# 用法: ./auto_screenshot.sh

set -e

PROJECT_DIR="/Users/qigangye/projects/Secretsnap/iOS"
SCHEME="SecretSnap"
DEVICE="iPhone 17 Pro Max"
IPAD_DEVICE="iPad Pro 13-inch (M5)"
OUTPUT_BASE="$PROJECT_DIR/aso_screenshots"
DERIVED_DATA="$PROJECT_DIR/.derivedData"

# 13 种语言
LANGUAGES=(en zh-Hans zh-Hant ja ko de fr es pt it ru vi th)

# 模拟器语言代码 → App 内显示名称映射 (for folder naming)
declare -A LANG_MAP
LANG_MAP[en]="en"
LANG_MAP[zh-Hans]="zh-Hans"
LANG_MAP[zh-Hant]="zh-Hant"
LANG_MAP[ja]="ja"
LANG_MAP[ko]="ko"
LANG_MAP[de]="de"
LANG_MAP[fr]="fr"
LANG_MAP[es]="es"
LANG_MAP[pt]="pt"
LANG_MAP[it]="it"
LANG_MAP[ru]="ru"
LANG_MAP[vi]="vi"
LANG_MAP[th]="th"

# 模拟器地区代码 (用于设置语言环境)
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

echo "===1. 启动模拟器==="
xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl boot "$IPAD_DEVICE" 2>/dev/null || true
sleep 3

echo "===2. Build app==="
cd "$PROJECT_DIR"
xcodebuild \
    -project SecretSnap.xcodeproj \
    -scheme "$SCHEME" \
    -configuration Debug \
    -destination "platform=iOS Simulator,name=$DEVICE" \
    -derivedDataPath "$DERIVED_DATA" \
    CODE_SIGNING_ALLOWED=NO \
    -quiet \
    build 2>&1 | tail -5

APP_PATH=$(find "$DERIVED_DATA" -name "SecretSnap.app" -type d | head -1)
echo "App path: $APP_PATH"

if [ -z "$APP_PATH" ]; then
    echo "❌ Build failed, no .app found"
    exit 1
fi

# 安装 app 到模拟器
echo "===3. Install app==="
xcrun simctl install "$DEVICE" "$APP_PATH" 2>&1
xcrun simctl install "$IPAD_DEVICE" "$APP_PATH" 2>&1

# 启动 app bundle id
BUNDLE_ID="com.secretsnap.app"

# 截图函数
screenshot_lang() {
    local device=$1
    local lang=$2
    local locale=$3
    local suffix=$4
    local outdir=$5

    echo "  📱 $device / $lang → $outdir"

    # 1. 设置模拟器语言
    xcrun simctl shutdown "$device" 2>/dev/null || true
    sleep 1
    xcrun simctl boot "$device" 2>/dev/null
    sleep 2

    # 设置语言环境
    xcrun simctl spawn "$device" defaults write -g AppleLanguages "(('$lang',))" 2>/dev/null || true
    xcrun simctl spawn "$device" defaults write -g AppleLocale "$locale" 2>/dev/null || true

    # 重启使语言生效
    xcrun simctl shutdown "$device" 2>/dev/null || true
    sleep 1
    xcrun simctl boot "$device" 2>/dev/null
    sleep 3

    # 2. 安装 app
    xcrun simctl install "$device" "$APP_PATH" 2>/dev/null

    # 3. 启动 app
    xcrun simctl launch "$device" "$BUNDLE_ID" 2>&1
    sleep 5  # 等 app 启动

    # 4. 截屏
    mkdir -p "$outdir"
    for screen in 01_onboarding_01 02_onboarding_02 03_onboarding_03 04_paywall 05_gallery; do
        xcrun simctl io "$device" screenshot "$outdir/${screen}.png" 2>/dev/null
    done

    # 5. 关闭 app
    xcrun simctl terminate "$device" "$BUNDLE_ID" 2>/dev/null
}

# 截图 iPhone
echo "===4. 截图 iPhone 17 Pro Max (6.9\")==="
for lang in "${LANGUAGES[@]}"; do
    outdir="$OUTPUT_BASE/6.9/${LANG_MAP[$lang]}"
    screenshot_lang "$DEVICE" "$lang" "${LOCALE_MAP[$lang]}" "iphone" "$outdir"
done

# 截图 iPad
echo "===5. 截图 iPad Pro 13-inch==="
for lang in "${LANGUAGES[@]}"; do
    outdir="$OUTPUT_BASE/ipad_native/${LANG_MAP[$lang]}"
    screenshot_lang "$IPAD_DEVICE" "$lang" "${LOCALE_MAP[$lang]}" "ipad" "$outdir"
done

echo "===完成==="
ls -la "$OUTPUT_BASE/6.9/" 2>/dev/null
ls -la "$OUTPUT_BASE/ipad_native/" 2>/dev/null
