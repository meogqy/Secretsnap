#!/usr/bin/env python3
"""Re-render Android's vector icon (drawable/app_icon.xml) at 1024x1024 for iOS App Store."""
from PIL import Image, ImageDraw
import sys

PURPLE = (103, 80, 164, 255)  # #6750A4
WHITE = (255, 255, 255, 255)
SIZE = 1024


def render():
    # Render at 1024 then downscale for anti-aliased edges.
    SUPER = 2048
    s = SUPER
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Scale factor: original viewport 200, target super s
    k = s / 200.0  # = 10.24

    def to_x(v):
        return v * k

    # 1) Full purple background (rounded square for iOS)
    radius = int(45 * k)  # ~45/200 of width — iOS-ish squircle radius
    d.rounded_rectangle((0, 0, s - 1, s - 1), radius=radius, fill=PURPLE)

    # 2) White horizontal bar at top (path: M50,55 L50,72 L150,72 L150,55 Z)
    bar = [
        (to_x(50), to_x(55)),
        (to_x(50), to_x(72)),
        (to_x(150), to_x(72)),
        (to_x(150), to_x(55)),
    ]
    d.polygon(bar, fill=WHITE)

    # 3) The shackle (semicircle on top): two subpaths.
    #    "M100,28 m-22,0 a22,22 0 1,0 44,0 a22,22 0 1,0 -44,0" — full circle outline (evenOdd)
    #    "M100,30 a20,20 0 0,1 20,20 L100,72 L80,50 a20,20 0 0,1 20,-20" — inner notch
    #    Combined with fillType=evenOdd, this gives a "U" shape (a circle with bottom cut off as a triangle).
    #    We'll draw it as: a filled circle MINUS a triangular notch at the bottom.
    cx_shackle = to_x(100)
    cy_shackle = to_x(28)
    r_outer = to_x(22)
    r_inner = to_x(20)

    # Outer circle
    d.ellipse(
        (cx_shackle - r_outer, cy_shackle - r_outer, cx_shackle + r_outer, cy_shackle + r_outer),
        fill=WHITE,
    )
    # Cut out the triangle at the bottom: triangle from (cx-r_inner, cy) → (cx+r_inner, cy) → (cx, to_x(72))
    tri = [
        (cx_shackle - r_inner, cy_shackle + r_inner * 0.95),
        (cx_shackle + r_inner, cy_shackle + r_inner * 0.95),
        (cx_shackle, to_x(72)),
    ]
    # We can't truly cut out with PIL, but we can paint the triangle in purple.
    # However, the shackle's bottom is at y~50 (cy + r ≈ 50), and the cut should be from the
    # inside of the ring downward to y=72. The triangle vertices: (80,50), (120,50), (100,72).
    # After scaling:
    tri = [
        (to_x(80), to_x(50)),
        (to_x(120), to_x(50)),
        (to_x(100), to_x(72)),
    ]
    d.polygon(tri, fill=PURPLE)

    # 4) White padlock body: rounded rect M58,72 L142,72 A8,8 0 0,1 150,80 L150,162 A8,8 0 0,1 142,170 L58,170 A8,8 0 0,1 50,162 L50,80 A8,8 0 0,1 58,72 Z
    body_box = (to_x(50), to_x(72), to_x(150), to_x(170))
    body_radius = int(8 * k)
    d.rounded_rectangle(body_box, radius=body_radius, fill=WHITE)

    # 5) Inner purple slot: rounded rect M70,92 L130,92 A4,4 0 0,1 134,96 L134,142 A4,4 0 0,1 130,146 L70,146 A4,4 0 0,1 66,142 L66,96 A4,4 0 0,1 70,92 Z
    slot_box = (to_x(66), to_x(92), to_x(134), to_x(146))
    slot_radius = int(4 * k)
    d.rounded_rectangle(slot_box, radius=slot_radius, fill=PURPLE)

    # 6) White keyhole circle: m100,108 m-8,0 a8,8 0 1,0 16,0 a8,8 0 1,0 -16,0
    kh_cx, kh_cy = to_x(100), to_x(108)
    kh_r = to_x(8)
    d.ellipse((kh_cx - kh_r, kh_cy - kh_r, kh_cx + kh_r, kh_cy + kh_r), fill=WHITE)

    # 7) White vertical line from (100,116) to (100,134), stroke 4, round cap
    line_w = int(4 * k)
    d.line([(kh_cx, to_x(116)), (kh_cx, to_x(134))], fill=WHITE, width=line_w)
    # Round caps: PIL line doesn't support linecap, but we can paint two small circles at the ends.
    cap_r = line_w // 2
    d.ellipse((kh_cx - cap_r, to_x(116) - cap_r, kh_cx + cap_r, to_x(116) + cap_r), fill=WHITE)
    d.ellipse((kh_cx - cap_r, to_x(134) - cap_r, kh_cx + cap_r, to_x(134) + cap_r), fill=WHITE)

    # Downscale to 1024 with high-quality resampling
    final = img.resize((SIZE, SIZE), Image.LANCZOS)
    return final


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/Users/qigangye/projects/Privatealbum/IOS/SecretSnap/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png"
    icon = render()
    icon.save(out, format="PNG")
    print(f"Saved: {out}  size={icon.size}")
