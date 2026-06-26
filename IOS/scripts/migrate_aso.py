#!/usr/bin/env python3
"""One-time migration: data/aso/*.txt → data/aso/store-metadata.yaml.

Also validates that core fields match the legacy files byte-for-byte (after normalization).

Usage:
  python3 scripts/migrate_aso.py              # migrate if YAML missing or --force
  python3 scripts/migrate_aso.py --validate   # compare YAML vs remaining .txt files
  python3 scripts/migrate_aso.py --force      # overwrite YAML from .txt
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from aso_metadata import (  # noqa: E402
    ASO_MASTER,
    load_master,
    migrate_txt_dir,
    parse_legacy_txt,
    save_master,
)

ASO_DIR = ROOT / "data/aso"
CORE_FIELDS = ("title", "subtitle", "description", "keywords")


def normalize(text: str) -> str:
    return text.replace("\r\n", "\n").strip()


def validate_against_txt() -> list[str]:
    errors: list[str] = []
    if not ASO_MASTER.exists():
        errors.append(f"Missing master file: {ASO_MASTER}")
        return errors

    data = load_master()
    locales = data.get("locales", {})
    txt_files = sorted(ASO_DIR.glob("*.txt"))
    if not txt_files:
        errors.append("No legacy .txt files found to validate against.")
        return errors

    for path in txt_files:
        loc = path.stem
        legacy = parse_legacy_txt(path)
        current = locales.get(loc)
        if not current:
            errors.append(f"{loc}: missing from store-metadata.yaml")
            continue
        for field in CORE_FIELDS:
            leg = normalize(legacy.get(field, ""))
            cur = normalize(current.get(field, ""))
            if leg != cur:
                errors.append(
                    f"{loc}.{field}: mismatch (legacy {len(leg)} chars vs yaml {len(cur)} chars)"
                )
        # Extended fields (must not lose data)
        for field in ("promotional_text", "whats_new"):
            leg = normalize(legacy.get(field, ""))
            cur = normalize(current.get(field, ""))
            if leg != cur:
                errors.append(f"{loc}.{field}: mismatch")
        leg_caps = legacy.get("screenshot_captions") or []
        cur_caps = current.get("screenshot_captions") or []
        if len(leg_caps) != len(cur_caps):
            errors.append(f"{loc}.screenshot_captions: count {len(cur_caps)} != {len(leg_caps)}")
        else:
            for i, (leg_c, cur_c) in enumerate(zip(leg_caps, cur_caps)):
                if leg_c.get("headline") != cur_c.get("headline") or leg_c.get("subline") != cur_c.get("subline"):
                    errors.append(f"{loc}.screenshot_captions[{i}]: mismatch")

    checksums = data.get("meta", {}).get("source_checksum_bytes", {})
    for path in txt_files:
        loc = path.stem
        expected = checksums.get(loc)
        actual = len(path.read_text(encoding="utf-8"))
        if expected is not None and expected != actual:
            errors.append(f"{loc}: checksum drift (recorded {expected}, file {actual} bytes)")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Migrate legacy ASO .txt files to store-metadata.yaml")
    parser.add_argument("--force", action="store_true", help="Overwrite existing YAML from .txt")
    parser.add_argument("--validate", action="store_true", help="Validate YAML against .txt (no write)")
    args = parser.parse_args()

    txt_files = list(ASO_DIR.glob("*.txt"))
    if args.validate:
        errors = validate_against_txt()
        if errors:
            print("Validation FAILED:")
            for e in errors:
                print(f"  - {e}")
            return 1
        print(f"Validation OK — {len(txt_files)} locales match store-metadata.yaml")
        return 0

    if not txt_files:
        print("No .txt files to migrate.", file=sys.stderr)
        return 1

    if ASO_MASTER.exists() and not args.force:
        print(f"{ASO_MASTER} already exists. Use --force to overwrite from .txt")
        return 0

    data = migrate_txt_dir(ASO_DIR)
    save_master(data)
    print(f"Wrote {ASO_MASTER} ({len(data['locales'])} locales)")

    errors = validate_against_txt()
    if errors:
        print("Post-migration validation FAILED:")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("Post-migration validation OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
