#!/usr/bin/env python3
"""Compose App Store Connect screenshots (1290×2796) from raw UI captures + ASO captions.

Reads:
  - data/aso/store-metadata.yaml          → screenshot_captions per locale
  - data/aso/screenshot-storyboard.yaml   → slide → raw file mapping
  - aso_screenshots/<locale>/             → raw PNGs (from XCUITest or manual)

Writes:
  - aso_screenshots/<locale>/asc/01.png … 05.png  (ready for ASC upload)

Usage:
  cd iOS
  python3 scripts/compose_aso_screenshots.py --all
  python3 scripts/compose_aso_screenshots.py --locale zh-Hans --locale en
  python3 scripts/compose_aso_screenshots.py --all --sync-raw   # copy L10n picks first
"""

from __future__ import annotations

import argparse
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from aso_metadata import load_master  # noqa: E402

ASO_SHOT_DIR = ROOT / "aso_screenshots"
L10N_SHOTS = ROOT / "DerivedData" / "Regression" / "L10nScreenshots"
STORYBOARD = ROOT / "data" / "aso" / "screenshot-storyboard.yaml"

# ASC 6.7" iPhone portrait
ASC_W, ASC_H = 1290, 2796
HEADER_H = 520
PHONE_MARGIN_X = 90
PHONE_TOP = HEADER_H + 40
PHONE_BOTTOM_PAD = 80

BRAND_TOP = (0x00, 0x6A, 0x66)
BRAND_BOTTOM = (0x50, 0xC9, 0xC3)

# slide index → raw page aliases (first match wins)
SLIDE_RAW_ALIASES: list[list[str]] = [
    ["onboarding_01"],
    ["gallery_main", "gallery", "gallery_empty", "gallery_subscribe_gate"],
    ["onboarding_02"],
    ["onboarding_03"],
    ["paywall"],
]

SLIDE_ASC_NAMES = [
    "01_private_vault",
    "02_import_organize",
    "03_intrusion_alerts",
    "04_disguise_mode",
    "05_luban_lock_pro",
]


def _require_pillow():
    try:
        from PIL import Image, ImageDraw, ImageFont  # noqa: F401
    except ImportError:
        print("Install Pillow: pip install Pillow", file=sys.stderr)
        raise SystemExit(1)


def _load_font(size: int, bold: bool = False) -> "ImageFont.FreeTypeFont":
    from PIL import ImageFont

    candidates = [
        "/System/Library/Fonts/PingFang.ttc",
        "/System/Library/Fonts/STHeiti Medium.ttc",
        "/System/Library/Fonts/Supplemental/Arial Unicode.ttf",
        "/Library/Fonts/Arial Unicode.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]
    if bold:
        candidates = [
            "/System/Library/Fonts/PingFang.ttc",
            "/System/Library/Fonts/STHeiti Medium.ttc",
        ] + candidates
    for path in candidates:
        if Path(path).exists():
            try:
                # PingFang.ttc index 0 = regular, some fonts need index
                return ImageFont.truetype(path, size=size, index=0 if bold else 1 if "PingFang" in path else 0)
            except OSError:
                try:
                    return ImageFont.truetype(path, size=size)
                except OSError:
                    continue
    return ImageFont.load_default()


def _gradient_bg(w: int, h: int):
    from PIL import Image

    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        r = int(BRAND_TOP[0] + (BRAND_BOTTOM[0] - BRAND_TOP[0]) * t)
        g = int(BRAND_TOP[1] + (BRAND_BOTTOM[1] - BRAND_TOP[1]) * t)
        b = int(BRAND_TOP[2] + (BRAND_BOTTOM[2] - BRAND_TOP[2]) * t)
        for x in range(w):
            px[x, y] = (r, g, b)
    return img


def _wrap_text(draw, text: str, font, max_width: int) -> list[str]:
    if not text:
        return []
    words = text.replace("·", " · ").split()
    lines: list[str] = []
    current = ""
    for word in words:
        trial = f"{current} {word}".strip() if current else word
        if draw.textlength(trial, font=font) <= max_width:
            current = trial
        else:
            if current:
                lines.append(current)
            # CJK / long tokens: char-wrap
            if draw.textlength(word, font=font) > max_width:
                chunk = ""
                for ch in word:
                    t2 = chunk + ch
                    if draw.textlength(t2, font=font) <= max_width:
                        chunk = t2
                    else:
                        if chunk:
                            lines.append(chunk)
                        chunk = ch
                current = chunk
            else:
                current = word
    if current:
        lines.append(current)
    return lines[:3]


def _find_raw(locale: str, page: str) -> Path | None:
    loc_dir = ASO_SHOT_DIR / locale
    l10n_dir = L10N_SHOTS / locale
    for p in (
        loc_dir / f"{page}.png",
        loc_dir / f"01_{page}.png",
        loc_dir / f"02_{page}.png",
        loc_dir / f"03_{page}.png",
        loc_dir / f"04_{page}.png",
        loc_dir / f"05_{page}.png",
        l10n_dir / f"{locale}_{page}.png",
    ):
        if p.exists():
            return p
    for p in sorted(loc_dir.glob(f"*_{page}.png")):
        return p
    return None


def _resolve_raw(locale: str, aliases: list[str]) -> Path | None:
    for page in aliases:
        found = _find_raw(locale, page)
        if found:
            return found
    return None


def sync_raw_from_l10n(locale: str) -> int:
    src_dir = L10N_SHOTS / locale
    dst_dir = ASO_SHOT_DIR / locale
    if not src_dir.is_dir():
        return 0
    dst_dir.mkdir(parents=True, exist_ok=True)
    n = 0
    for png in sorted(src_dir.glob(f"{locale}_*.png")):
        page = png.stem.replace(f"{locale}_", "", 1)
        idx_map = {
            "onboarding_01": 1,
            "onboarding_02": 2,
            "onboarding_03": 3,
            "paywall": 4,
            "gallery_main": 5,
            "gallery": 5,
            "gallery_empty": 5,
        }
        idx = idx_map.get(page)
        dst = dst_dir / (f"{idx:02d}_{page}.png" if idx else png.name)
        shutil.copy2(png, dst)
        n += 1
    return n


def compose_slide(raw: Path, headline: str, subline: str, out: Path) -> None:
    from PIL import Image, ImageDraw

    canvas = _gradient_bg(ASC_W, ASC_H)
    draw = ImageDraw.Draw(canvas)

    title_font = _load_font(72, bold=True)
    sub_font = _load_font(44, bold=False)
    pad_x = 80
    max_w = ASC_W - pad_x * 2

    y = 72
    for line in _wrap_text(draw, headline, title_font, max_w):
        draw.text((pad_x, y), line, fill=(255, 255, 255), font=title_font)
        y += 86

    y += 12
    for line in _wrap_text(draw, subline, sub_font, max_w):
        draw.text((pad_x, y), line, fill=(230, 250, 248), font=sub_font)
        y += 58

    phone = Image.open(raw).convert("RGBA")
    avail_h = ASC_H - PHONE_TOP - PHONE_BOTTOM_PAD
    avail_w = ASC_W - PHONE_MARGIN_X * 2
    scale = min(avail_w / phone.width, avail_h / phone.height)
    nw, nh = int(phone.width * scale), int(phone.height * scale)
    phone = phone.resize((nw, nh), Image.Resampling.LANCZOS)

    # Rounded mask
    radius = 48
    mask = Image.new("L", (nw, nh), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle((0, 0, nw, nh), radius=radius, fill=255)
    phone.putalpha(mask)

    px = (ASC_W - nw) // 2
    py = PHONE_TOP + (avail_h - nh) // 2
    canvas.paste(phone, (px, py), phone)

    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(out, "PNG", optimize=True)


def compose_locale(locale: str, data: dict) -> list[Path]:
    entry = data["locales"].get(locale)
    if not entry:
        print(f"  skip {locale}: not in store-metadata.yaml")
        return []
    captions = entry.get("screenshot_captions") or []
    if len(captions) < 5:
        print(f"  skip {locale}: need 5 screenshot_captions")
        return []

    written: list[Path] = []
    asc_dir = ASO_SHOT_DIR / locale / "asc"
    for i, aliases in enumerate(SLIDE_RAW_ALIASES):
        raw = _resolve_raw(locale, aliases)
        if not raw:
            print(f"  ! {locale} slide {i+1}: missing raw ({aliases})")
            continue
        cap = captions[i]
        out = asc_dir / f"{SLIDE_ASC_NAMES[i]}.png"
        compose_slide(raw, cap.get("headline", ""), cap.get("subline", ""), out)
        written.append(out)
        print(f"  ✓ {out.relative_to(ROOT)}")
    return written


def main() -> int:
    _require_pillow()
    parser = argparse.ArgumentParser(description="Compose ASC 1290×2796 screenshots")
    parser.add_argument("--locale", action="append", default=[], help="e.g. zh-Hans, en")
    parser.add_argument("--all", action="store_true", help="All locales in store-metadata.yaml")
    parser.add_argument("--sync-raw", action="store_true", help="Copy L10nScreenshots → aso_screenshots first")
    args = parser.parse_args()

    data = load_master()
    locales = sorted(data.get("locales", {}).keys()) if args.all else args.locale
    if not locales:
        print("Specify --all or --locale", file=sys.stderr)
        return 1

    total = 0
    for loc in locales:
        print(f"\n[{loc}]")
        if args.sync_raw:
            n = sync_raw_from_l10n(loc)
            if n:
                print(f"  synced {n} raw PNGs from L10nScreenshots")
        outs = compose_locale(loc, data)
        total += len(outs)

    print(f"\nDone — {total} ASC frames written under aso_screenshots/*/asc/")
    return 0 if total else 1


if __name__ == "__main__":
    raise SystemExit(main())
