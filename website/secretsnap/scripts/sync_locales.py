#!/usr/bin/env python3
"""Sync website locale JSON files against locales/en.json (source of truth).

Adds missing keys to each target locale using English fallback values.
Never overwrites existing translations. Output key order mirrors en.json.

Usage (from website/lubanlock):
  python3 scripts/sync_locales.py              # patch all non-en locales
  python3 scripts/sync_locales.py --dry-run    # report only, no writes
  python3 scripts/sync_locales.py --locale de  # single locale
  python3 scripts/sync_locales.py --report     # missing-key report (no writes)
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
LOCALES_DIR = ROOT / "locales"
MASTER_FILE = LOCALES_DIR / "en.json"
INDENT = 2


def load_json(path: Path) -> dict[str, Any]:
    with path.open(encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, dict):
        raise ValueError(f"{path} must contain a JSON object at the root")
    return data


def flatten_keys(obj: Any, prefix: str = "") -> set[str]:
    keys: set[str] = set()
    if isinstance(obj, dict):
        for key, value in obj.items():
            path = f"{prefix}.{key}" if prefix else key
            keys.add(path)
            keys.update(flatten_keys(value, path))
    return keys


def merge_missing(master: Any, target: Any) -> Any:
    """Return tree following master shape; keep existing target values."""
    if isinstance(master, dict):
        result: dict[str, Any] = {}
        target_dict = target if isinstance(target, dict) else {}
        for key, master_val in master.items():
            if key in target_dict:
                result[key] = merge_missing(master_val, target_dict[key])
            else:
                result[key] = master_val
        return result

    return target if target is not None else master


def reorder_like_master(master: Any, target: Any) -> Any:
    """Rebuild target using master's key order; preserve extra keys at end."""
    if not isinstance(master, dict):
        return target

    target_dict = target if isinstance(target, dict) else {}
    ordered: dict[str, Any] = {}

    for key, master_val in master.items():
        if key in target_dict:
            ordered[key] = reorder_like_master(master_val, target_dict[key])
        else:
            ordered[key] = master_val

    for key, value in target_dict.items():
        if key not in ordered:
            ordered[key] = value

    return ordered


def write_json(path: Path, data: dict[str, Any]) -> None:
    path.write_text(
        json.dumps(data, ensure_ascii=False, indent=INDENT) + "\n",
        encoding="utf-8",
    )


def ensure_locale_files() -> list[str]:
    """Create empty locale JSON stubs for every supported non-en locale."""
    try:
        from locale_config import SUPPORTED_LOCALES
    except ImportError:
        return []

    created: list[str] = []
    for code in SUPPORTED_LOCALES:
        if code == "en":
            continue
        path = LOCALES_DIR / f"{code}.json"
        if not path.exists():
            write_json(path, {})
            created.append(code)
    return created


def discover_locales(explicit: list[str] | None) -> list[Path]:
    if explicit:
        paths = []
        for code in explicit:
            if code == "en":
                print("Skipping master locale: en", file=sys.stderr)
                continue
            path = LOCALES_DIR / f"{code}.json"
            if not path.exists():
                raise SystemExit(f"Locale file not found: {path}")
            paths.append(path)
        return paths

    return sorted(
        p for p in LOCALES_DIR.glob("*.json")
        if p.name != MASTER_FILE.name and not p.name.startswith("secretsnap_")
    )


def sync_locale(master: dict[str, Any], path: Path, *, dry_run: bool, report_only: bool) -> int:
    locale = path.stem
    target = load_json(path) if path.exists() else {}
    merged = reorder_like_master(master, merge_missing(master, target))

    master_keys = flatten_keys(master)
    target_keys = flatten_keys(target)
    missing_before = sorted(master_keys - target_keys)

    if report_only or dry_run:
        print(f"{locale}: {len(missing_before)} missing key(s)")
        for key in missing_before:
            print(f"  + {key}")
        return len(missing_before)

    if not missing_before:
        print(f"{locale}: up to date ({len(master_keys)} keys)")
        return 0

    write_json(path, merged)
    print(f"{locale}: patched {len(missing_before)} key(s) → {path.relative_to(ROOT)}")
    for key in missing_before[:10]:
        print(f"  + {key}")
    if len(missing_before) > 10:
        print(f"  … and {len(missing_before) - 10} more")
    return len(missing_before)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sync locale JSON files with en.json (fill missing keys only)"
    )
    parser.add_argument("--locale", action="append", default=[], help="Locale code(s), e.g. de th")
    parser.add_argument("--dry-run", action="store_true", help="List missing keys without writing")
    parser.add_argument("--report", action="store_true", help="Alias for --dry-run")
    args = parser.parse_args()

    if not MASTER_FILE.exists():
        print(f"Master file missing: {MASTER_FILE}", file=sys.stderr)
        return 1

    master = load_json(MASTER_FILE)
    created = ensure_locale_files()
    if created:
        print(f"Created locale stubs: {', '.join(created)}")
        print()
    targets = discover_locales(args.locale or None)
    if not targets:
        print(f"No target locale files in {LOCALES_DIR}", file=sys.stderr)
        return 1

    dry = args.dry_run or args.report
    total_missing = 0
    print(f"Master: {MASTER_FILE.relative_to(ROOT)} ({len(flatten_keys(master))} keys)")
    print()

    for path in targets:
        total_missing += sync_locale(master, path, dry_run=dry, report_only=dry)

    print()
    if dry:
        print(f"Total missing keys: {total_missing} (no files modified)")
    else:
        print(f"Done. Filled {total_missing} missing key(s) across {len(targets)} locale file(s).")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
