#!/bin/bash
# ASO 截屏一键脚本
# 流程:
#   1. 启动 iPhone 17 Pro Max 模拟器
#   2. 把 iOS/seed_media/ 推到模拟器 app sandbox
#   3. 跑 LocalizationScreenshotUITests
#   4. 输出到 DerivedData/Regression/L10nScreenshots/

set -e

PROJECT_DIR="/Users/qigangye/projects/Secretsnap/iOS"
DEVICE="iPhone 17 Pro Max"
BUNDLE_ID="com.secretsnap.app"
SEED_SRC="$PROJECT_DIR/seed_media"
OUTPUT_DIR="$PROJECT_DIR/DerivedData/Regression/L10nScreenshots"

echo "═══════════════════════════════════════"
echo "📸 ASO 截屏一键脚本"
echo "═══════════════════════════════════════"
echo "📱 模拟器: $DEVICE"
echo "📦 App ID: $BUNDLE_ID"
echo "📂 素材:   $SEED_SRC"
echo "📂 输出:   $OUTPUT_DIR"
echo ""

# 1. 启动模拟器
echo "═══ 1. 启动模拟器 ═══"
xcrun simctl boot "$DEVICE" 2>/dev/null || echo "已启动"
xcrun simctl bootstatus "$DEVICE" -b 2>&1 | tail -1

# 2. 把 seed_media 推到 app sandbox
echo ""
echo "═══ 2. 推送 seed_media 到 app sandbox ═══"
# 安装一次 app (如果没装)
APP_PATH="$PROJECT_DIR/.derivedData/Build/Products/Debug-iphonesimulator/SecretSnap.app"
if [ ! -d "$APP_PATH" ]; then
    echo "Building app first..."
    xcodebuild -project "$PROJECT_DIR/SecretSnap.xcodeproj" \
        -scheme SecretSnap \
        -configuration Debug \
        -destination "platform=iOS Simulator,name=$DEVICE" \
        -derivedDataPath "$PROJECT_DIR/.derivedData" \
        CODE_SIGNING_ALLOWED=NO \
        -quiet build 2>&1 | tail -3
fi

# 安装 app (会创建 container)
xcrun simctl install "$DEVICE" "$APP_PATH" 2>&1

# 拿到 container 路径
CONTAINER=$(xcrun simctl get_app_container "$DEVICE" "$BUNDLE_ID" data 2>/dev/null)
if [ -z "$CONTAINER" ]; then
    echo "❌ 拿不到 app container 路径"
    exit 1
fi
echo "Container: $CONTAINER"

DEST="$CONTAINER/Documents/seed_media"
rm -rf "$DEST"
mkdir -p "$DEST"
cp "$SEED_SRC"/* "$DEST/"
echo "✅ 已推 $(ls "$SEED_SRC" | wc -l | tr -d ' ') 个文件到 $DEST"

# 3. 跑测试
echo ""
echo "═══ 3. 跑 ASO 截屏测试 (13 语言 × 7 帧) ═══"
cd "$PROJECT_DIR"
xcodebuild test \
    -project SecretSnap.xcodeproj \
    -scheme SecretSnap \
    -destination "platform=iOS Simulator,name=$DEVICE" \
    -only-testing:SecretSnapUITests/LocalizationScreenshotUITests/testCaptureASOStoreScreenshots \
    -derivedDataPath .derivedData \
    CODE_SIGNING_ALLOWED=NO \
    2>&1 | tail -30

# 4. 整理输出
echo ""
echo "═══ 4. 整理输出 ═══"
if [ -d "$OUTPUT_DIR" ]; then
    echo "✅ 找到 $(find "$OUTPUT_DIR" -name "*.png" | wc -l | tr -d ' ') 张截图"
    echo ""
    echo "===各语言截屏统计==="
    for lang_dir in "$OUTPUT_DIR"/*/; do
        lang=$(basename "$lang_dir")
        count=$(ls "$lang_dir"/*.png 2>/dev/null | wc -l | tr -d ' ')
        echo "  $lang: $count 张"
    done
    echo ""
    echo "═══════════════════════════════════════"
    echo "✅ 全部完成"
    echo "═══════════════════════════════════════"
    echo "下一步: 打开 Finder 查看截图"
    echo "open $OUTPUT_DIR/en/"
else
    echo "❌ 输出目录不存在: $OUTPUT_DIR"
    exit 1
fi