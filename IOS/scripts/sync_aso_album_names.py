#!/usr/bin/env python3
"""Sync aso_album_names.yml → Swift harness tables + ASO-Factory secretsnap.json.

Usage:
  python3 scripts/sync_aso_album_names.py
  python3 scripts/sync_aso_album_names.py --validate
  python3 scripts/sync_aso_album_names.py --dry-run
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("PyYAML required: pip install pyyaml", file=sys.stderr)
    raise SystemExit(1)

ROOT = Path(__file__).resolve().parents[1]
ALBUMS_YML = ROOT / "aso_album_names.yml"
LANGUAGES_YML = ROOT / "languages.yml"
ASO_CONFIG = Path(__file__).resolve().parents[3] / "ASO-Factory" / "configs" / "secretsnap.json"

SWIFT_TARGETS = [
    ROOT / "SecretSnapUITests" / "UITestHelpers.swift",
    ROOT / "SecretSnap" / "Support" / "UITestLaunchSupport.swift",
]

TABLE_MARKER = "private static let asoAlbumNameTable: [String: (family: String, travel: String, video: String)] = ["
TABLE_END = "    ]"


def load_canonical_locales() -> list[str]:
    data = yaml.safe_load(LANGUAGES_YML.read_text(encoding="utf-8"))
    raw = data.get("all_languages", "")
    if isinstance(raw, str):
        return raw.split()
    if isinstance(raw, list):
        return raw
    raise SystemExit(f"Could not parse all_languages from {LANGUAGES_YML}")


def load_albums() -> dict[str, dict[str, str]]:
    data = yaml.safe_load(ALBUMS_YML.read_text(encoding="utf-8"))
    albums = data.get("albums") or {}
    if not isinstance(albums, dict):
        raise SystemExit(f"Invalid albums section in {ALBUMS_YML}")
    return albums


def swift_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


def format_swift_table(albums: dict[str, dict[str, str]], order: list[str]) -> str:
    lines = [TABLE_MARKER]
    for loc in order:
        entry = albums[loc]
        family = swift_escape(entry["family"])
        travel = swift_escape(entry["travel"])
        video = swift_escape(entry["video"])
        key = f'"{loc}":'
        pad = max(11, len(key) + 2)
        lines.append(
            f'        {key.ljust(pad)}("{family}", "{travel}", "{video}"),'
        )
    lines.append(TABLE_END)
    return "\n".join(lines)


def replace_swift_table(path: Path, table_block: str) -> bool:
    text = path.read_text(encoding="utf-8")
    pattern = re.compile(
        re.escape(TABLE_MARKER) + r".*?" + re.escape(TABLE_END),
        re.DOTALL,
    )
    if not pattern.search(text):
        raise SystemExit(f"asoAlbumNameTable marker not found in {path}")
    new_text = pattern.sub(table_block, text, count=1)
    if new_text == text:
        return False
    path.write_text(new_text, encoding="utf-8")
    return True


def aso_config_locale(ios_locale: str) -> str:
    return "en-US" if ios_locale == "en" else ios_locale


def build_localized_seed_albums(albums: dict[str, dict[str, str]], order: list[str]) -> dict:
    out = {
        "_comment": (
            "Generated from SecretSnap/iOS/aso_album_names.yml — "
            "run: python3 scripts/sync_aso_album_names.py"
        ),
    }
    for loc in order:
        cfg_loc = aso_config_locale(loc)
        entry = albums[loc]
        out[cfg_loc] = {
            "family": entry["family"],
            "travel": entry["travel"],
            "video": entry["video"],
        }
    return out


def update_aso_config(albums: dict[str, dict[str, str]], order: list[str]) -> bool:
    if not ASO_CONFIG.exists():
        print(f"WARN: ASO config not found: {ASO_CONFIG}", file=sys.stderr)
        return False
    cfg = json.loads(ASO_CONFIG.read_text(encoding="utf-8"))
    languages = [aso_config_locale(loc) for loc in order]
    seed = build_localized_seed_albums(albums, order)
    changed = cfg.get("languages") != languages or cfg.get("localized_seed_albums") != seed
    cfg["languages"] = languages
    cfg["localized_seed_albums"] = seed
    ASO_CONFIG.write_text(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return changed


def validate(albums: dict[str, dict[str, str]], order: list[str]) -> list[str]:
    errors: list[str] = []
    if len(order) != 41:
        errors.append(f"languages.yml lists {len(order)} locales (expected 41)")
    missing = [loc for loc in order if loc not in albums]
    extra = sorted(set(albums.keys()) - set(order))
    if missing:
        errors.append(f"aso_album_names.yml missing locales: {', '.join(missing)}")
    if extra:
        errors.append(f"aso_album_names.yml has unknown locales: {', '.join(extra)}")
    for loc in order:
        entry = albums.get(loc)
        if not entry:
            continue
        for field in ("family", "travel", "video"):
            val = (entry.get(field) or "").strip()
            if not val:
                errors.append(f"{loc}: empty {field}")
        if loc != "en":
            fam = (entry.get("family") or "").strip()
            trav = (entry.get("travel") or "").strip()
            if fam == "Family" and trav == "Travel":
                errors.append(f"{loc}: album names still English fallback")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Sync ASO seed album names to Swift + ASO-Factory")
    parser.add_argument("--validate", action="store_true", help="Validate only; do not write files")
    parser.add_argument("--dry-run", action="store_true", help="Print actions without writing")
    args = parser.parse_args()

    order = load_canonical_locales()
    albums = load_albums()
    errors = validate(albums, order)
    if errors:
        print("Validation FAILED:", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1

    if args.validate:
        print(f"OK — {len(order)} locales in aso_album_names.yml align with languages.yml")
        return 0

    table_block = format_swift_table(albums, order)

    if args.dry_run:
        print(f"Would update {len(SWIFT_TARGETS)} Swift files and {ASO_CONFIG}")
        print(table_block[:400] + "...")
        return 0

    for path in SWIFT_TARGETS:
        if replace_swift_table(path, table_block):
            print(f"Updated {path.relative_to(ROOT)}")
        else:
            print(f"Unchanged {path.relative_to(ROOT)}")

    if update_aso_config(albums, order):
        print(f"Updated {ASO_CONFIG}")
    else:
        print(f"Unchanged {ASO_CONFIG}")

    print(f"Synced {len(order)} locales (41 LTR)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
