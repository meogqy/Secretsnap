#!/usr/bin/env python3
"""Generate LubanLock iOS app icon: teal background, white padlock with keyhole."""
from PIL import Image, ImageDraw, ImageFilter
import math
import sys

SIZE = 1024
BG = (0, 106, 102, 255)
FG = (255, 255, 255, 255)
KEYHOLE = (0, 106, 102, 255)


def make_icon(size=SIZE, path=None):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Background rounded square
    corner_radius = int(size * 0.225)
    draw.rounded_rectangle((0, 0, size - 1, size - 1), radius=corner_radius, fill=BG)

    # Subtle top highlight
    gradient = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gradient)
    for y in range(size):
        alpha = int(35 * (1 - y / size))
        gd.line([(0, y), (size, y)], fill=(255, 255, 255, max(0, alpha)))
    img = Image.alpha_composite(img, gradient)

    draw = ImageDraw.Draw(img)

    cx = size / 2
    body_w = size * 0.6
    body_h = size * 0.45
    body_x0 = cx - body_w / 2
    body_y0 = size * 0.50
    body_x1 = cx + body_w / 2
    body_y1 = body_y0 + body_h
    body_radius = int(size * 0.07)

    # --- Padlock shackle: outer ring drawn as a wide stroked circle, then lower half erased ---
    shackle_w = size * 0.36
    shackle_thickness = size * 0.065
    arc_r_outer = shackle_w / 2
    arc_cy = body_y0 + shackle_thickness * 0.4

    shackle_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shackle_layer)
    sd.arc(
        (cx - arc_r_outer, arc_cy - arc_r_outer, cx + arc_r_outer, arc_cy + arc_r_outer),
        start=180, end=360, fill=FG, width=int(shackle_thickness + 4),
    )
    # Erase the bottom of the ring (anything below body top with a margin)
    erase_y0 = body_y0 - 4
    sd.rectangle((0, erase_y0, size, size), fill=(0, 0, 0, 0))
    # Re-draw the part we want by clipping with bg color
    sd.rounded_rectangle(
        (0, erase_y0, size, size),
        radius=corner_radius,
        fill=(0, 0, 0, 0),
    )
    img = Image.alpha_composite(img, shackle_layer)
    draw = ImageDraw.Draw(img)

    # --- Padlock body ---
    draw.rounded_rectangle(
        (body_x0, body_y0, body_x1, body_y1),
        radius=body_radius,
        fill=FG,
    )

    # --- Keyhole (circle + drop) ---
    keyhole_cy = body_y0 + body_h * 0.42
    keyhole_r = size * 0.058
    draw.ellipse(
        (cx - keyhole_r, keyhole_cy - keyhole_r, cx + keyhole_r, keyhole_cy + keyhole_r),
        fill=KEYHOLE,
    )
    drop_top = keyhole_cy + keyhole_r * 0.15
    drop_bot = body_y1 - body_h * 0.13
    drop_w_top = keyhole_r * 1.05
    drop_w_bot = keyhole_r * 0.55
    drop_poly = [
        (cx - drop_w_top, drop_top),
        (cx + drop_w_top, drop_top),
        (cx + drop_w_bot, drop_bot),
        (cx, drop_bot + keyhole_r * 0.1),
        (cx - drop_w_bot, drop_bot),
    ]
    draw.polygon(drop_poly, fill=KEYHOLE)

    # Soft drop shadow under body
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd2 = ImageDraw.Draw(shadow)
    sd2.rounded_rectangle(
        (body_x0, body_y1 - 2, body_x1, body_y1 + size * 0.03),
        radius=body_radius,
        fill=(0, 0, 0, 60),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=size * 0.01))
    img = Image.alpha_composite(img, shadow)

    img.save(path or "icon.png", format="PNG")
    return path


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "icon.png"
    make_icon(SIZE, out)
    print(f"Generated {out}")
