#!/usr/bin/env python3
"""Rebrand imported locale JSON: Luban Lock → SecretSnap (bulk string replace)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
LOCALES_DIR = ROOT / "locales"

REPLACEMENTS: list[tuple[str, str]] = [
    ("Luban Lock", "SecretSnap"),
    ("lubanlock.app", "secretsnap.lubanlock.app"),
    ("contact@lubanlock.app", "contact.app"),
    ("© 2026 Luban Lock", "© 2026 SecretSnap"),
]


def walk_replace(value: Any) -> Any:
    if isinstance(value, dict):
        return {key: walk_replace(child) for key, child in value.items()}
    if isinstance(value, list):
        return [walk_replace(child) for child in value]
    if isinstance(value, str):
        result = value
        for old, new in REPLACEMENTS:
            result = result.replace(old, new)
        # Catch remaining Luban Lock variants in HTML entities or spacing
        result = re.sub(r"Luban\s+Lock", "SecretSnap", result)
        return result
    return value


def main() -> None:
    updated = 0
    for path in sorted(LOCALES_DIR.glob("*.json")):
        if path.name == "en.json":
            continue
        doc = json.loads(path.read_text(encoding="utf-8"))
        rebranded = walk_replace(doc)
        if rebranded != doc:
            path.write_text(json.dumps(rebranded, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            updated += 1
            print(f"Rebranded {path.name}")
    print(f"Done. Updated {updated} locale file(s).")


if __name__ == "__main__":
    main()
