#!/usr/bin/env python3
"""Generate SecretSnap iOS app icon as a 3D-looking Luban lock (Chinese wooden puzzle)."""
from PIL import Image, ImageDraw, ImageFilter
import math
import sys

SIZE = 1024

# Brand palette
BG_TOP = (0, 106, 102)      # #006A66 deep teal
BG_BOT = (1, 51, 49)        # #013331 darker teal
ACCENT = (78, 218, 212)     # #4EDAD4 light teal (highlight)
WOOD_TOP = (255, 250, 240)  # ivory
WOOD_BOT = (220, 195, 150)  # warm beige shadow
WOOD_DEEP = (160, 130, 80)  # deep wood shadow for grooves
DARK = (60, 50, 40)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def make_icon(size=SIZE, path=None):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    # --- Background: gradient rounded square ---
    bg = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bgd = ImageDraw.Draw(bg)
    corner_radius = int(size * 0.225)
    bgd.rounded_rectangle((0, 0, size - 1, size - 1), radius=corner_radius, fill=BG_TOP + (255,))

    grad = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for y in range(size):
        t = y / size
        c = lerp(BG_TOP, BG_BOT, t)
        gd.line([(0, y), (size, y)], fill=c + (255,))
    grad_mask = Image.new("L", (size, size), 0)
    gmd = ImageDraw.Draw(grad_mask)
    gmd.rounded_rectangle((0, 0, size - 1, size - 1), radius=corner_radius, fill=255)
    grad.putalpha(grad_mask)
    img = Image.alpha_composite(img, grad)

    # --- Subtle radial highlight from top-left ---
    hl = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hl)
    for r in range(int(size * 0.7), 0, -10):
        a = int(28 * (1 - r / (size * 0.7)))
        hd.ellipse((size * 0.1 - r, size * 0.05 - r, size * 0.1 + r, size * 0.05 + r), fill=(255, 255, 255, max(0, a)))
    hl = hl.filter(ImageFilter.GaussianBlur(radius=size * 0.08))
    hl_mask = Image.new("L", (size, size), 0)
    hmd = ImageDraw.Draw(hl_mask)
    hmd.rounded_rectangle((0, 0, size - 1, size - 1), radius=corner_radius, fill=255)
    hl.putalpha(hl_mask)
    img = Image.alpha_composite(img, hl)

    draw = ImageDraw.Draw(img)

    # --- Wooden Luban block puzzle: 6 wood sticks interlocking ---
    # We'll draw a 3D isometric-ish view of a cross-shaped wooden block.
    # 3 sticks horizontal (front), 3 vertical (back) — classic Luban style.

    cx = size / 2
    cy = size / 2

    # Sizes
    stick_len = size * 0.66
    stick_thick = size * 0.13
    notch_depth = stick_thick * 0.4

    # Tilt the whole assembly (slight 3D look via affine shear)
    def tilt(stick_layer, angle_deg=8, scale_x=1.0, scale_y=0.95):
        # Simple transform: rotate a bit + slight perspective squash
        return stick_layer.rotate(angle_deg, resample=Image.BICUBIC, expand=False)

    # Build the 3 horizontal sticks (back, middle, front) - drawn first
    sticks = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sticks)

    # Coordinates of the 3 horizontal bars: top, middle (z=0, longest), bottom
    # We'll draw each as a wooden bar with gradient + grooves

    def draw_wood_bar(canvas, x0, y0, x1, y1, top_color, bot_color, deep_color):
        cd = ImageDraw.Draw(canvas)
        # Bar gradient
        bar = Image.new("RGBA", (int(x1 - x0) + 4, int(y1 - y0) + 4), (0, 0, 0, 0))
        bd = ImageDraw.Draw(bar)
        bw, bh = bar.size
        for y in range(bh):
            t = y / max(1, bh - 1)
            c = lerp(top_color, bot_color, t)
            bd.line([(0, y), (bw, y)], fill=c + (255,))
        # Rounded ends
        mask = Image.new("L", bar.size, 0)
        md = ImageDraw.Draw(mask)
        r = int(bh / 2)
        md.rounded_rectangle((0, 0, bw - 1, bh - 1), radius=r, fill=255)
        bar.putalpha(mask)
        canvas.paste(bar, (int(x0) - 2, int(y0) - 2), bar)

    # Three horizontal bars, stacked with slight Y offset for 3D effect
    h_y_center = cy
    h_x0 = cx - stick_len / 2
    h_x1 = cx + stick_len / 2

    # Top horizontal bar (slightly higher, behind)
    draw_wood_bar(sticks, h_x0, h_y_center - stick_thick * 1.0, h_x1, h_y_center - stick_thick * 0.1, WOOD_TOP, WOOD_BOT, WOOD_DEEP)
    # Middle horizontal bar (most prominent)
    draw_wood_bar(sticks, h_x0, h_y_center - stick_thick * 0.45, h_x1, h_y_center + stick_thick * 0.45, WOOD_TOP, WOOD_BOT, WOOD_DEEP)
    # Bottom horizontal bar
    draw_wood_bar(sticks, h_x0, h_y_center + stick_thick * 0.1, h_x1, h_y_center + stick_thick * 1.0, WOOD_TOP, WOOD_BOT, WOOD_DEEP)

    # Three vertical bars overlapping
    v_y0 = cy - stick_len / 2
    v_y1 = cy + stick_len / 2
    v_x_center = cx

    # Left vertical bar
    draw_wood_bar(sticks, v_x_center - stick_thick * 1.0, v_y0, v_x_center - stick_thick * 0.1, v_y1, WOOD_TOP, WOOD_BOT, WOOD_DEEP)
    # Center vertical bar
    draw_wood_bar(sticks, v_x_center - stick_thick * 0.45, v_y0, v_x_center + stick_thick * 0.45, v_y1, WOOD_TOP, WOOD_BOT, WOOD_DEEP)
    # Right vertical bar
    draw_wood_bar(sticks, v_x_center + stick_thick * 0.1, v_y0, v_x_center + stick_thick * 1.0, v_y1, WOOD_TOP, WOOD_BOT, WOOD_DEEP)

    # Tilt the whole thing for a 3D look
    sticks = sticks.rotate(-6, resample=Image.BICUBIC, center=(int(cx), int(cy)))

    # Soft drop shadow under the puzzle
    shadow_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ssd = ImageDraw.Draw(shadow_layer)
    ssd.ellipse(
        (cx - stick_len * 0.4, cy + stick_len * 0.42, cx + stick_len * 0.4, cy + stick_len * 0.55),
        fill=(0, 0, 0, 110),
    )
    shadow_layer = shadow_layer.filter(ImageFilter.GaussianBlur(radius=size * 0.022))
    img = Image.alpha_composite(img, shadow_layer)
    img = Image.alpha_composite(img, sticks)

    # --- Center accent: a small glowing teal circle (the "core" hidden inside the lock) ---
    core = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cd = ImageDraw.Draw(core)
    core_r = size * 0.07
    cd.ellipse(
        (cx - core_r, cy - core_r, cx + core_r, cy + core_r),
        fill=ACCENT + (255,),
    )
    # glow
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd2 = ImageDraw.Draw(glow)
    for r in range(int(core_r * 2.2), int(core_r), -2):
        a = int(60 * (1 - (r - core_r) / core_r))
        gd2.ellipse((cx - r, cy - r, cx + r, cy + r), fill=ACCENT + (max(0, a),))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=size * 0.012))
    img = Image.alpha_composite(img, glow)
    img = Image.alpha_composite(img, core)

    # --- Wood grain lines for premium feel ---
    grain = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd3 = ImageDraw.Draw(grain)
    import random
    random.seed(42)
    for _ in range(60):
        y_off = random.uniform(-stick_len / 2, stick_len / 2)
        x_off = random.uniform(-stick_len / 2, stick_len / 2)
        g_len = random.uniform(stick_thick * 0.3, stick_thick * 1.2)
        gd3.line(
            [(cx + x_off, cy + y_off), (cx + x_off + g_len, cy + y_off + random.uniform(-2, 2))],
            fill=(160, 130, 80, 35),
            width=2,
        )
    img = Image.alpha_composite(img, grain)

    img.save(path or "icon.png", format="PNG")
    return path


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "icon.png"
    make_icon(SIZE, out)
    print(f"Generated {out}")
