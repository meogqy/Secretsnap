#!/usr/bin/env python3
"""Find the icon region: look for the largest non-white bounding box in the upper portion."""
from PIL import Image
import numpy as np

SRC = "/Users/qigangye/projects/Privatealbum/Android/photok-zh1.png"
img = Image.open(SRC).convert("RGBA")
arr = np.array(img)
h, w = arr.shape[:2]

# Non-white: any pixel that's not near-white (saturation or dark)
r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
brightness = (r.astype(int) + g.astype(int) + b.astype(int)) / 3
non_white = brightness < 230  # anything noticeably colored

# Focus on top 1/3 of the image (where the icon should be)
top_section = non_white[:h // 3, :]
row_density = top_section.sum(axis=1)
print(f"Top 1/3 max row density: {row_density.max()}")

# Find the row range with the highest density (use 80% of max as threshold)
if row_density.max() > 0:
    thresh = row_density.max() * 0.3
    active_rows = np.where(row_density > thresh)[0]
    if len(active_rows) > 0:
        y0, y1 = active_rows[0], active_rows[-1] + 1
        # Find x range within these rows
        ymask = non_white[y0:y1, :]
        col_density = ymask.sum(axis=0)
        active_cols = np.where(col_density > col_density.max() * 0.3)[0]
        if len(active_cols) > 0:
            x0, x1 = active_cols[0], active_cols[-1] + 1
            print(f"Detected region: ({x0}, {y0}) → ({x1}, {y1})  size={x1-x0}x{y1-y0}")
            icon = img.crop((x0, y0, x1, y1))
            icon.save("/Users/qigangye/projects/Privatealbum/IOS/scripts/icon-detected.png")
            print("Saved preview: scripts/icon-detected.png")
