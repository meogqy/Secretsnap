#!/usr/bin/env python3
"""Create locale-prefixed HTML mirrors for static hosting (e.g. /de/features/).

Each mirror is identical to the English template — i18n.js detects the language from the URL path.
Locales are auto-discovered from locales/*.json (excluding en.json).

Run after editing any root-level HTML page:

  python3 scripts/sync-locale-pages.py
  python3 scripts/sync-locale-pages.py --locale th
"""

from __future__ import annotations

import argparse
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES_DIR = ROOT / "locales"
MASTER = "en.json"
PAGES = [
    "index.html",
    "features/index.html",
    "support/index.html",
    "privacy/index.html",
    "terms/index.html",
]


def discover_locales(explicit: list[str] | None) -> list[str]:
    if explicit:
        return [loc for loc in explicit if loc != "en"]
    return sorted(
        p.stem for p in LOCALES_DIR.glob("*.json") if p.name != MASTER
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Mirror HTML pages into locale subfolders")
    parser.add_argument("--locale", action="append", default=[], help="Locale code(s), e.g. de th")
    args = parser.parse_args()

    locales = discover_locales(args.locale or None)
    if not locales:
        raise SystemExit(f"No target locales found in {LOCALES_DIR}")

    for loc in locales:
        for page in PAGES:
            src = ROOT / page
            dst = ROOT / loc / page
            if not src.exists():
                raise SystemExit(f"Missing source page: {src}")
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            print(f"Copied {src.relative_to(ROOT)} → {dst.relative_to(ROOT)}")

    print(f"Synced {len(locales)} locale(s): {', '.join(locales)}")


if __name__ == "__main__":
    main()
