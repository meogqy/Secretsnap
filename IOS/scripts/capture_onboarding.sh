#!/bin/bash
# 简化版：每种语言截 3 张 onboarding 引导页
# 配合你手动翻页使用

PROJECT_DIR="/Users/qigangye/projects/Privatealbum/iOS"
DEVICE="iPhone 17 Pro Max"
IPAD_DEVICE="iPad Pro 13-inch (M5)"
BUNDLE_ID="com.secretsnap.app"
OUTPUT_BASE="$PROJECT_DIR/aso_screenshots"

# 13 种语言
LANGUAGES=("en" "zh-Hans" "zh-Hant" "ja" "ko" "de" "fr" "es" "pt" "it" "ru" "vi" "th")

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

# 截图函数
screenshot_iphone() {
    local lang=$1
    local outdir="$OUTPUT_BASE/iphone_simulator/${lang}"
    mkdir -p "$outdir"

    # 重新应用状态栏 (每次启动后都要)
    xcrun simctl status_bar "$DEVICE" override \
        --time "9:41" \
        --batteryState charged \
        --batteryLevel 100 \
        --cellularBars 4 \
        --wifiBars 3 2>/dev/null

    # 启动 app (如果没在跑)
    xcrun simctl launch "$DEVICE" "$BUNDLE_ID" 2>&1 | head -1
    sleep 4  # 等启动 + 通知弹窗

    # 自动模拟点 "Allow" (通知权限)
    # 通知弹窗默认在屏幕中心, "Allow" 按钮在右侧
    # iPhone 17 Pro Max 屏幕 1320x2868, Allow 按钮约 (920, 1500)
    # 我们用 simctl ui 操作
    xcrun simctl io "$DEVICE" --help >/dev/null 2>&1  # 占位

    echo ""
    echo "📱 $lang / iPhone - 准备就绪"
    echo "   👉 在模拟器里: 1) 点 Allow  2) 走到 onboarding 第1屏"
    echo "   👉 然后按回车开始截 3 张"
    read -r

    xcrun simctl io "$DEVICE" screenshot "$outdir/01_onboarding_01.png" 2>/dev/null
    echo "   ✅ 01_onboarding_01.png"

    echo "   👉 滑到第 2 屏 (模拟器: Cmd+Right 或鼠标向左拖动) 然后回车"
    read -r

    xcrun simctl io "$DEVICE" screenshot "$outdir/02_onboarding_02.png" 2>/dev/null
    echo "   ✅ 02_onboarding_02.png"

    echo "   👉 滑到第 3 屏 然后回车"
    read -r

    xcrun simctl io "$DEVICE" screenshot "$outdir/03_onboarding_03.png" 2>/dev/null
    echo "   ✅ 03_onboarding_03.png"
}

switch_lang() {
    local lang=$1

    echo ""
    echo "═══ 切语言: $lang ═══"

    # 关闭 app
    xcrun simctl terminate "$DEVICE" "$BUNDLE_ID" 2>/dev/null
    sleep 1

    # 关闭模拟器
    xcrun simctl shutdown "$DEVICE" 2>/dev/null
    sleep 1

    # 启动 + 写语言偏好
    xcrun simctl boot "$DEVICE" 2>/dev/null
    xcrun simctl bootstatus "$DEVICE" -b 2>&1 | tail -1

    xcrun simctl spawn "$DEVICE" defaults write -g AppleLanguages "('${lang}',)"
    xcrun simctl spawn "$DEVICE" defaults write -g AppleLocale "${LOCALE_MAP[$lang]}"

    # 重启生效
    xcrun simctl shutdown "$DEVICE" 2>/dev/null
    sleep 1
    xcrun simctl boot "$DEVICE" 2>/dev/null
    xcrun simctl bootstatus "$DEVICE" -b 2>&1 | tail -1
    sleep 2

    # 重置 app 数据 (让 onboarding 重新显示)
    # uninstall + reinstall
    APP_PATH="$PROJECT_DIR/.derivedData/Build/Products/Debug-iphonesimulator/SecretSnap.app"
    xcrun simctl uninstall "$DEVICE" "$BUNDLE_ID" 2>/dev/null
    xcrun simctl install "$DEVICE" "$APP_PATH" 2>/dev/null

    # 重新应用状态栏
    xcrun simctl status_bar "$DEVICE" override \
        --time "9:41" \
        --batteryState charged \
        --batteryLevel 100 \
        --cellularBars 4 \
        --wifiBars 3 2>/dev/null
}

# 主流程
echo "═══════════════════════════════════════"
echo "📸 引导页批量截图 (3 张 × 13 语言)"
echo "═══════════════════════════════════════"
echo ""

# 先截 en
screenshot_iphone "en"

# 然后 12 种其他语言
for lang in "${LANGUAGES[@]:1}"; do
    switch_lang "$lang"
    screenshot_iphone "$lang"
done

echo ""
echo "═══════════════════════════════════════"
echo "✅ 完成! 共 39 张"
echo "═══════════════════════════════════════"
find "$OUTPUT_BASE/iphone_simulator" -name "*.png" | wc -l | xargs echo "文件数:"