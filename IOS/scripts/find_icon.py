#!/usr/bin/env python3
"""Scan the Android screenshot for the largest non-white rectangular logo region."""
from PIL import Image
import numpy as np

SRC = "/Users/qigangye/projects/Privatealbum/Android/photok-zh1.png"
img = Image.open(SRC).convert("RGBA")
arr = np.array(img)
h, w = arr.shape[:2]
print(f"Image: {w}x{h}")

# Find purple-ish pixels (Material You purple #6750A4 is roughly R~103 G~80 B~164)
r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
purple_mask = (r > 80) & (r < 130) & (g > 60) & (g < 100) & (b > 130) & (b < 200)

# Density of purple per row
row_density = purple_mask.sum(axis=1)
# Print top 20 rows with most purple
top_rows = np.argsort(row_density)[-30:][::-1]
print("Top purple rows:", sorted(top_rows.tolist())[:10], "...", sorted(top_rows.tolist())[-5:])

# Find the y-range where purple is most concentrated
threshold = row_density.max() * 0.3
in_region = row_density > threshold
print(f"Threshold: {threshold}, max: {row_density.max()}")
# Find contiguous regions
regions = []
in_run = False
start = 0
for i, v in enumerate(in_region):
    if v and not in_run:
        start = i
        in_run = True
    elif not v and in_run:
        regions.append((start, i, row_density[start:i].sum()))
        in_run = False
if in_run:
    regions.append((start, len(in_region), row_density[start:].sum()))

regions.sort(key=lambda x: -x[2])
print("Top 3 purple regions (y0, y1, total_pixels):")
for r_ in regions[:3]:
    print(f"  y={r_[0]}..{r_[1]} (height={r_[1]-r_[0]}) px={r_[2]}")

# Pick the topmost large region as the icon candidate
if regions:
    y0, y1, _ = regions[0]
    if y1 - y0 < 200:
        # Region too thin, try next
        for cand in regions[1:]:
            if cand[1] - cand[0] >= 200:
                y0, y1, _ = cand
                break
    # Find x-range for this y
    ymask = purple_mask[y0:y1]
    col_density = ymask.sum(axis=0)
    xs = np.where(col_density > 0)[0]
    if len(xs) > 0:
        x0, x1 = xs[0], xs[-1] + 1
        # Add small padding
        pad = 20
        x0 = max(0, x0 - pad)
        y0 = max(0, y0 - pad)
        x1 = min(w, x1 + pad)
        y1 = min(h, y1 + pad)
        print(f"\nIcon region: ({x0}, {y0}) → ({x1}, {y1})")
        # Crop
        icon = img.crop((x0, y0, x1, y1))
        # Save preview
        icon.save("/Users/qigangye/projects/Privatealbum/IOS/scripts/icon-detected.png")
        print(f"Saved detection preview to scripts/icon-detected.png  size={icon.size}")
