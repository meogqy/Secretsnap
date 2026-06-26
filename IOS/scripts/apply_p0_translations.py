#!/usr/bin/env python3
"""Apply P0 manual translations (onboarding, paywall, unlock) to catalog."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
P0 = ROOT / "data/translations/p0-overrides.json"


def main() -> None:
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    overrides = json.loads(P0.read_text(encoding="utf-8"))
    stats: dict[str, int] = {}

    for locale, entries in overrides.items():
        for key, value in entries.items():
            if key not in catalog["strings"]:
                continue
            catalog["strings"][key].setdefault("localizations", {})[locale] = {
                "stringUnit": {"state": "translated", "value": value}
            }
            stats[locale] = stats.get(locale, 0) + 1

    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for loc, n in sorted(stats.items()):
        print(f"  {loc}: +{n} P0 keys")
    print(f"Wrote {CATALOG}")


if __name__ == "__main__":
    main()
