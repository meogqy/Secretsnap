#!/usr/bin/env python3
"""Repair empty rich-text link tags in locale JSON (contact email & policy URLs)."""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES_DIR = ROOT / "locales"

EMAIL = "contact.app"
PRIVACY_URL = "https://secretsnap.lubanlock.app/privacy"
TERMS_URL = "https://secretsnap.lubanlock.app/terms"

KEY_FIXES: dict[str, str] = {
    "privacy.s11Body": PRIVACY_URL,
    "privacy.s12Body": EMAIL,
    "terms.s14Body": TERMS_URL,
    "terms.s16Body": EMAIL,
}


def repair_link_tag(body: str, inner: str) -> str:
    """Replace broken <1></1> variants with populated link text."""
    body = re.sub(r"<1></1></1>", f"<1>{inner}</1>", body)
    body = re.sub(r"<1></1><strong>", f"<1>{inner}</1>", body)
    body = re.sub(r"<1></1>", f"<1>{inner}</1>", body, count=1)
    return body


def fix_locale(data: dict) -> list[str]:
    changed: list[str] = []
    for dotted, inner in KEY_FIXES.items():
        section, key = dotted.split(".", 1)
        block = data.get(section)
        if not isinstance(block, dict) or key not in block:
            continue
        original = block[key]
        if not isinstance(original, str):
            continue
        fixed = repair_link_tag(original, inner)
        if fixed != original:
            block[key] = fixed
            changed.append(dotted)
    return changed


def main() -> None:
    total = 0
    for path in sorted(LOCALES_DIR.glob("*.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        changed = fix_locale(data)
        if changed:
            path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            print(f"{path.name}: fixed {', '.join(changed)}")
            total += len(changed)
    print(f"Done. Repaired {total} field(s).")


if __name__ == "__main__":
    main()
