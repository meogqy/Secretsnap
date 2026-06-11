#!/usr/bin/env python3
"""Extract the Luban lock icon from the Android screenshot and resize to 1024x1024."""
from PIL import Image
import sys

SRC = "/Users/qigangye/projects/Privatealbum/Android/photok-zh1.png"
OUT = sys.argv[1] if len(sys.argv) > 1 else "/Users/qigangye/projects/Privatealbum/IOS/LubanLock/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png"

img = Image.open(SRC).convert("RGBA")
w, h = img.size
print(f"Source: {w}x{h}")

# The icon appears to be in the top-right region of the Android screenshot.
# From the rendered preview, the circular logo is roughly at (right=~900, top=~150), with radius ~140.
# Crop a square region that contains the icon, then we'll center it.

# Try multiple candidate crop regions and pick the one that is most "icon-like"
# (largest area, fully opaque, central subject). For now use manual estimate.
candidates = [
    ("top-right-logo", (760, 100, 1060, 400)),  # x0, y0, x1, y1
    ("top-right-wide", (700, 80, 1080, 460)),
    ("centered-top", (650, 50, 1080, 480)),
]

# Best guess: icon is in top-right around (760-1060, 100-400)
crop_box = (760, 100, 1060, 400)
cropped = img.crop(crop_box)
print(f"Cropped to: {cropped.size}")

# Save preview
cropped.save("/Users/qigangye/projects/Privatealbum/IOS/scripts/icon-extracted-preview.png")

# Resize to 1024x1024, maintaining aspect ratio with transparent padding
target = 1024
ratio = target / max(cropped.size)
new_size = (int(cropped.size[0] * ratio), int(cropped.size[1] * ratio))
resized = cropped.resize(new_size, Image.LANCZOS)

# Paste onto 1024x1024 transparent canvas, centered
canvas = Image.new("RGBA", (target, target), (0, 0, 0, 0))
paste_x = (target - new_size[0]) // 2
paste_y = (target - new_size[1]) // 2
canvas.paste(resized, (paste_x, paste_y), resized)

# iOS will apply its own rounded-corner mask (since iOS 7, "pre-rendered" icons with
# transparent corners are accepted but the OS will still mask the icon as a squircle).
# However, the icon's own background is a soft circle on a non-purple bg, so we
# keep the original transparency.
canvas.save(OUT, format="PNG")
print(f"Saved: {OUT} ({canvas.size})")
