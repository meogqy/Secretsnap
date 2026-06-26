#!/usr/bin/env python3
"""One-shot migration: prune catalog + master.csv to SUPPORTED_LOCALES (12)."""

from __future__ import annotations

import csv
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from localization_config import EXCLUDED_LOCALES, SUPPORTED_LOCALES, SOURCE_LOCALE

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
MASTER = ROOT / "data/translations/master.csv"
REVIEW = ROOT / "data/translations/export-for-review.csv"

KEEP = set(SUPPORTED_LOCALES)
PRUNE = set(EXCLUDED_LOCALES)


def migrate_catalog() -> None:
    cat = json.loads(CATALOG.read_text(encoding="utf-8"))
    removed = renamed = seeded = 0
    for entry in cat["strings"].values():
        locs = entry.setdefault("localizations", {})
        # pt-BR → pt
        if "pt-BR" in locs and "pt" not in locs:
            locs["pt"] = locs.pop("pt-BR")
            renamed += 1
        elif "pt-BR" in locs:
            del locs["pt-BR"]
            removed += 1
        # zh-Hant seed from zh-Hans
        if "zh-Hant" not in locs and "zh-Hans" in locs:
            zh = locs["zh-Hans"]["stringUnit"]["value"]
            if zh.strip():
                locs["zh-Hant"] = {
                    "stringUnit": {
                        "state": "needs_review",
                        "value": zh,
                    }
                }
                seeded += 1
        for loc in list(locs.keys()):
            if loc not in KEEP:
                del locs[loc]
                removed += 1
    CATALOG.write_text(json.dumps(cat, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"catalog: removed={removed} pt_renamed={renamed} zh-Hant_seeded={seeded}")


def migrate_master() -> None:
    with MASTER.open(encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        old_fields = list(reader.fieldnames or [])
        rows = list(reader)

    new_fields = ["key", SOURCE_LOCALE] + [loc for loc in SUPPORTED_LOCALES if loc != SOURCE_LOCALE]
    out_rows: list[dict[str, str]] = []
    for row in rows:
        new_row: dict[str, str] = {"key": row.get("key", "")}
        for loc in new_fields:
            if loc == "key":
                continue
            val = row.get(loc, "")
            if loc == "pt" and not val.strip():
                val = row.get("pt-BR", "")
            if loc == "zh-Hant" and not val.strip():
                val = row.get("zh-Hans", "")
            new_row[loc] = val
        out_rows.append(new_row)

    with MASTER.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=new_fields)
        w.writeheader()
        w.writerows(out_rows)
    REVIEW.write_bytes(MASTER.read_bytes())
    dropped = [h for h in old_fields if h not in new_fields and h != "key"]
    print(f"master.csv: columns={new_fields}")
    print(f"master.csv: dropped={dropped}")


def main() -> None:
    migrate_catalog()
    migrate_master()


if __name__ == "__main__":
    main()
