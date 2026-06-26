#!/usr/bin/env python3
"""Generate in-app brand and onboarding illustration assets for SecretSnap."""
from __future__ import annotations

import json
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "SecretSnap/Resources/Assets.xcassets")
ICON_PATH = os.path.join(ASSETS, "AppIcon.appiconset/icon-1024.png")

# Brand palette
BRAND = (80, 201, 195)       # #50C9C3
BRAND_DARK = (0, 106, 102)   # #006A66
BRAND_DEEP = (1, 51, 49)     # #013331
ACCENT = (78, 218, 212)      # #4EDAD4
LIGHT_BG = (248, 253, 254)    # #F8FDFE
WHITE = (255, 255, 255)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def rounded_rect(draw, box, radius, fill):
    draw.rounded_rectangle(box, radius=radius, fill=fill)


def vertical_gradient(size, top, bottom):
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    w, h = size
    for y in range(h):
        c = lerp(top, bottom, y / max(1, h - 1))
        draw.line([(0, y), (w, y)], fill=c + (255,))
    return img


def make_imageset(name: str, filename: str, size: tuple[int, int]):
    folder = os.path.join(ASSETS, f"{name}.imageset")
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, filename)
    contents = {
        "images": [{"filename": filename, "idiom": "universal", "scale": "1x"}],
        "info": {"author": "xcode", "version": 1},
    }
    with open(os.path.join(folder, "Contents.json"), "w", encoding="utf-8") as f:
        json.dump(contents, f, indent=2)
    return folder, path


def save_logo():
    icon = Image.open(ICON_PATH).convert("RGBA")
    for name, px in [("AppLogo", 120), ("AppLogoLarge", 200)]:
        resized = icon.resize((px, px), Image.Resampling.LANCZOS)
        folder, path = make_imageset(name, f"{name}.png", (px, px))
        resized.save(path, format="PNG")
        print(f"Wrote {path}")


def draw_lock_hero(size: int) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx, cy = size / 2, size / 2

    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for r in range(int(size * 0.42), int(size * 0.18), -4):
        a = int(55 * (1 - (r - size * 0.18) / (size * 0.24)))
        gd.ellipse((cx - r, cy - r, cx + r, cy + r), fill=ACCENT + (max(0, a),))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=size * 0.04))
    img = Image.alpha_composite(img, glow)

    draw = ImageDraw.Draw(img)
    body_w, body_h = size * 0.36, size * 0.30
    body_top = cy + size * 0.02
    rounded_rect(
        draw,
        (cx - body_w / 2, body_top, cx + body_w / 2, body_top + body_h),
        int(size * 0.06),
        BRAND_DARK + (255,),
    )
    rounded_rect(
        draw,
        (cx - body_w / 2 + size * 0.02, body_top + size * 0.02, cx + body_w / 2 - size * 0.02, body_top + body_h - size * 0.02),
        int(size * 0.05),
        lerp(BRAND_DARK, BRAND_DEEP, 0.5) + (255,),
    )

    shackle_outer = size * 0.34
    shackle_thick = size * 0.09
    draw.arc(
        (cx - shackle_outer, cy - shackle_outer * 1.15, cx + shackle_outer, cy + shackle_outer * 0.55),
        start=200,
        end=-20,
        fill=WHITE + (255,),
        width=int(shackle_thick),
    )
    draw.arc(
        (cx - shackle_outer + shackle_thick * 0.35, cy - shackle_outer * 1.05, cx + shackle_outer - shackle_thick * 0.35, cy + shackle_outer * 0.45),
        start=200,
        end=-20,
        fill=BRAND + (255,),
        width=int(shackle_thick * 0.55),
    )

    keyhole_r = size * 0.045
    draw.ellipse(
        (cx - keyhole_r, body_top + body_h * 0.38 - keyhole_r, cx + keyhole_r, body_top + body_h * 0.38 + keyhole_r),
        fill=ACCENT + (255,),
    )
    draw.rectangle(
        (cx - keyhole_r * 0.45, body_top + body_h * 0.38, cx + keyhole_r * 0.45, body_top + body_h * 0.72),
        fill=ACCENT + (255,),
    )
    return img


def save_lock_hero():
    img = draw_lock_hero(400)
    folder, path = make_imageset("AuthLockHero", "AuthLockHero.png", (400, 400))
    img.save(path, format="PNG")
    print(f"Wrote {path}")


def slide_canvas(w=600, h=600):
    base = vertical_gradient((w, h), LIGHT_BG, lerp(LIGHT_BG, BRAND, 0.35))
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    rounded_rect(od, (24, 24, w - 24, h - 24), 36, WHITE + (210,))
    return Image.alpha_composite(base.convert("RGBA"), overlay)


def save_slide(name: str, draw_fn):
    canvas = slide_canvas()
    draw_fn(ImageDraw.Draw(canvas), canvas.size)
    folder, path = make_imageset(name, f"{name}.png", canvas.size)
    canvas.save(path, format="PNG")
    print(f"Wrote {path}")


def slide1(draw, size):
    w, h = size
    cx, cy = w / 2, h / 2 - 20
    icon = Image.open(ICON_PATH).convert("RGBA").resize((int(w * 0.34), int(w * 0.34)), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", size, (0, 0, 0, 0))
    canvas.paste(icon, (int(cx - icon.width / 2), int(cy - icon.height / 2)), icon)
    return canvas


def draw_slides():
    def s1(d, size):
        pass

    def s2(d, size):
        w, h = size
        cx, cy = w / 2, h / 2 - 10
        lock = draw_lock_hero(220).resize((220, 220), Image.Resampling.LANCZOS)
        return lock

    # Re-implement with compositing
    def compose(name, builder):
        base = slide_canvas()
        overlay = builder(base.size)
        if overlay:
            base = Image.alpha_composite(base, overlay.convert("RGBA"))
        folder, path = make_imageset(name, f"{name}.png", base.size)
        base.save(path, format="PNG")
        print(f"Wrote {path}")

    compose("onboarding_hero_1", lambda s: slide1(None, s))
    compose("onboarding_hero_2", lambda s: _center(draw_lock_hero(240).resize((240, 240), Image.Resampling.LANCZOS), s))
    compose("onboarding_hero_3", lambda s: _draw_biometric(s))
    compose("onboarding_hero_4", lambda s: _draw_albums(s))
    compose("onboarding_hero_5", lambda s: _draw_import(s))


def _center(img: Image.Image, size):
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    layer.paste(img, (int((size[0] - img.width) / 2), int((size[1] - img.height) / 2 - 20)), img)
    return layer


def _draw_biometric(size):
    w, h = size
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx, cy = w / 2, h / 2 - 20
    r = 90
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=BRAND_DARK + (255,), width=6)
    for i in range(5):
        rr = r - 18 - i * 14
        d.arc((cx - rr, cy - rr, cx + rr, cy + rr), 200, 340, fill=BRAND + (220,), width=4)
    d.text((cx - 42, cy + r + 16), "Face ID", fill=BRAND_DARK + (255,))
    phone_w, phone_h = 90, 150
    px, py = cx + 120, cy - 20
    rounded_rect(d, (px, py, px + phone_w, py + phone_h), 14, BRAND_DEEP + (255,))
    rounded_rect(d, (px + 8, py + 24, px + phone_w - 8, py + phone_h - 16), 8, BRAND + (180,))
    return layer


def _draw_albums(size):
    w, h = size
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    colors = [BRAND, BRAND_DARK, ACCENT, lerp(BRAND, WHITE, 0.5)]
    x0, y0 = 110, 150
    cell, gap = 115, 16
    idx = 0
    for row in range(2):
        for col in range(2):
            x = x0 + col * (cell + gap)
            y = y0 + row * (cell + gap)
            rounded_rect(d, (x, y, x + cell, y + cell), 18, colors[idx % len(colors)] + (255,))
            idx += 1
    d.rounded_rectangle((x0 - 8, y0 + 2 * (cell + gap) + 8, x0 + 2 * (cell + gap) + cell, y0 + 2 * (cell + gap) + 48), radius=12, fill=BRAND_DARK + (220,))
    return layer


def _draw_import(size):
    w, h = size
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx, cy = w / 2, h / 2 - 10
    rounded_rect(d, (cx - 130, cy - 70, cx + 50, cy + 70), 20, BRAND + (200,))
    rounded_rect(d, (cx + 60, cy - 90, cx + 150, cy + 90), 20, BRAND_DARK + (255,))
    d.polygon([(cx + 20, cy), (cx + 75, cy - 35), (cx + 75, cy + 35)], fill=WHITE + (255,))
    d.text((cx - 118, cy + 95), "Import", fill=BRAND_DARK + (255,))
    d.text((cx + 72, cy + 105), "Backup", fill=BRAND_DARK + (255,))
    return layer


def main():
    if not os.path.exists(ICON_PATH):
        print(f"Missing icon at {ICON_PATH}", file=sys.stderr)
        sys.exit(1)
    save_logo()
    save_lock_hero()
    draw_slides()
    print("Done.")


if __name__ == "__main__":
    main()
