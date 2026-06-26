#!/usr/bin/env python3
"""
AirDrop 截屏自动归类脚本
- 监控 ~/Downloads 或 ~/Desktop
- 把 iPhone 截屏按顺序归到对应语言文件夹
- 用法: python3 airdrop_sorter.py
"""

import os
import shutil
import sys
import time
from pathlib import Path
from datetime import datetime

# 配置
SCREENSHOT_DIR = Path.home() / "Desktop" / "phone_raw"
OUTPUT_DIR = Path("/Users/qigangye/projects/Privatealbum/iOS/aso_screenshots/iphone_real")

# 13 种语言顺序
LANGUAGES = ["en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi", "th"]

# 每种语言 5 张固定文件名
SCREEN_NAMES = [
    "01_onboarding_01.png",
    "02_onboarding_02.png",
    "03_onboarding_03.png",
    "04_paywall.png",
    "05_gallery.png",
]

def is_iphone_screenshot(path: Path) -> bool:
    """检查是不是 iPhone 截屏 (文件名格式: IMG_XXXX.PNG 或 截屏.png)"""
    name = path.name
    if name.startswith("IMG_") and name.lower().endswith(".png"):
        return True
    if "截屏" in name or "screenshot" in name.lower():
        return True
    return False

def get_next_language_index() -> int:
    """获取下一个要填的语言索引"""
    for i, lang in enumerate(LANGUAGES):
        lang_dir = OUTPUT_DIR / lang
        if not lang_dir.exists():
            return i
        # 检查这个语言是否已经填满 5 张
        existing = list(lang_dir.glob("*.png"))
        if len(existing) < 5:
            return i
    return -1  # 全部填完

def get_next_slot_in_lang(lang: str) -> int:
    """获取指定语言下一个要填的位置"""
    lang_dir = OUTPUT_DIR / lang
    if not lang_dir.exists():
        return 0
    existing = sorted(lang_dir.glob("*.png"))
    return len(existing)

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    SCREENSHOT_DIR.mkdir(parents=True, exist_ok=True)

    print(f"📁 监控目录: {SCREENSHOT_DIR}")
    print(f"📂 输出目录: {OUTPUT_DIR}")
    print(f"🌍 语言顺序: {' → '.join(LANGUAGES)}")
    print(f"⏸️  按 Ctrl+C 停止")
    print()

    seen = set()
    last_check = time.time()

    try:
        while True:
            # 每 1 秒检查一次
            if time.time() - last_check < 1:
                time.sleep(0.5)
                continue
            last_check = time.time()

            # 找到所有新文件
            for f in SCREENSHOT_DIR.iterdir():
                if f in seen:
                    continue
                if not f.is_file():
                    continue
                if f.name.startswith("."):
                    continue
                if f.suffix.lower() not in [".png", ".jpg", ".jpeg", ".heic"]:
                    continue

                # 等待文件写入完成
                time.sleep(0.3)

                lang_idx = get_next_language_index()
                if lang_idx < 0:
                    print("🎉 所有 13 种语言 + 5 张图都填完了!")
                    return

                lang = LANGUAGES[lang_idx]
                slot = get_next_slot_in_lang(lang)

                if slot >= 5:
                    # 这个语言满了，找下一个
                    continue

                target_name = SCREEN_NAMES[slot]
                target_dir = OUTPUT_DIR / lang
                target_dir.mkdir(parents=True, exist_ok=True)
                target = target_dir / target_name

                # 移动文件
                shutil.move(str(f), str(target))
                seen.add(f)

                # 打印进度
                ts = datetime.now().strftime("%H:%M:%S")
                print(f"  ✅ [{ts}] {lang} / {target_name} ← {f.name}")
                print(f"      进度: {lang_idx + 1}/13 语言")

                # 显示当前完成度
                total = 0
                for l in LANGUAGES:
                    d = OUTPUT_DIR / l
                    if d.exists():
                        total += len(list(d.glob("*.png")))
                print(f"      总体: {total}/65 张图")
                print()

    except KeyboardInterrupt:
        print()
        print("⏹️ 停止")

if __name__ == "__main__":
    main()
