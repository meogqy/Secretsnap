#!/usr/bin/env python3
"""Apply SecretSnap-specific website copy (capture-first, not LubanLock import messaging)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
LOCALES_DIR = ROOT / "locales"
PATCHES_FILE = ROOT / "scripts" / "secretsnap_messaging.json"


def set_nested(obj: dict[str, Any], dotted: str, value: str) -> None:
    parts = dotted.split(".")
    cur = obj
    for part in parts[:-1]:
        nxt = cur.get(part)
        if not isinstance(nxt, dict):
            nxt = {}
            cur[part] = nxt
        cur = nxt
    cur[parts[-1]] = value


def main() -> None:
    data = json.loads(PATCHES_FILE.read_text(encoding="utf-8"))
    keys: list[str] = data["keys"]
    locales: dict[str, dict[str, str]] = data["locales"]

    for locale, values in locales.items():
        path = LOCALES_DIR / f"{locale}.json"
        if not path.exists():
            raise SystemExit(f"Missing locale file: {path}")
        doc = json.loads(path.read_text(encoding="utf-8"))
        for key in keys:
            if key not in values:
                raise SystemExit(f"{locale}: missing patch for {key}")
            set_nested(doc, key, values[key])
        path.write_text(json.dumps(doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Updated {path.relative_to(ROOT)} ({len(keys)} keys)")


if __name__ == "__main__":
    main()
