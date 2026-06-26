#!/usr/bin/env python3
"""Render App Store screenshots from HTML frames (1290×2796).

Uses the marketing frame at website/secretsnap/aso/ — styled from site brand + app locale strings.

Usage:
  cd iOS
  python3 scripts/export_aso_frame_data.py
  python3 scripts/render_aso_from_html.py --all
  python3 scripts/render_aso_from_html.py --locale zh-Hans --locale en

Requires: pip install playwright && playwright install chromium
"""

from __future__ import annotations

import argparse
import subprocess
import sys
import threading
import time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
WEB_ROOT = REPO / "website/secretsnap"
ASO_OUT = ROOT / "aso_screenshots"
FRAMES_JSON = WEB_ROOT / "aso/data/frames.json"
PORT = 8765

LOCALES = [
    "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi",
]

SLIDE_NAMES = [
    "01_private_vault",
    "02_import_organize",
    "03_intrusion_alerts",
    "04_disguise_mode",
    "05_luban_lock_pro",
]


def export_frames() -> None:
    subprocess.run([sys.executable, str(ROOT / "scripts/export_aso_frame_data.py")], check=True)


def start_server() -> ThreadingHTTPServer:
    import os

    os.chdir(WEB_ROOT)
    httpd = ThreadingHTTPServer(("127.0.0.1", PORT), SimpleHTTPRequestHandler)
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()
    time.sleep(0.3)
    return httpd


def render_all(locales: list[str]) -> int:
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("Install: pip install playwright && playwright install chromium", file=sys.stderr)
        return 1

    if not FRAMES_JSON.exists():
        export_frames()

    httpd = start_server()
    base = f"http://127.0.0.1:{PORT}/aso/index.html"
    total = 0

    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport={"width": 1290, "height": 2796}, device_scale_factor=1)

        for loc in locales:
            asc_dir = ASO_OUT / loc / "asc"
            asc_dir.mkdir(parents=True, exist_ok=True)
            print(f"\n[{loc}]")
            for slide in range(1, 6):
                url = f"{base}?locale={loc}&slide={slide}"
                page.goto(url, wait_until="networkidle")
                page.wait_for_selector("body[data-ready='1']", timeout=15000)
                out = asc_dir / f"{SLIDE_NAMES[slide - 1]}.png"
                page.locator("#frame").screenshot(path=str(out), type="png")
                print(f"  ✓ {out.relative_to(ROOT)}")
                total += 1

        browser.close()

    httpd.shutdown()
    print(f"\nDone — {total} ASC frames → aso_screenshots/*/asc/")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Render ASO frames from HTML")
    parser.add_argument("--locale", action="append", default=[])
    parser.add_argument("--all", action="store_true")
    args = parser.parse_args()

    locales = LOCALES if args.all else (args.locale or ["zh-Hans", "en"])
    export_frames()
    return render_all(locales)


if __name__ == "__main__":
    raise SystemExit(main())
