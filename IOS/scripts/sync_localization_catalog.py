#!/usr/bin/env python3
"""Sync Localizable.xcstrings with Android strings and export master CSV.

Workflow (run after adding L10n keys):
  python3 scripts/sync_localization_catalog.py --import-android --fill-missing --export-csv --report

Options:
  --import-android   Merge translations from Android values-*/strings.xml
  --fill-missing     Ensure every key has every supported locale (English fallback)
  --export-csv       Write data/translations/master.csv (central translation source)
  --import-csv       Apply non-empty cells from master.csv into the catalog
  --report           Print per-locale gap summary (non-zero exit if gaps remain)

App Store metadata (title, subtitle, description, keywords) lives in data/aso/store-metadata.yaml.
Cross-reference with this catalog via: python3 scripts/sync_aso_catalog.py --report
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
CATALOG_PATH = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
MASTER_CSV = ROOT / "data/translations/master.csv"
REVIEW_CSV = ROOT / "data/translations/export-for-review.csv"

from localization_config import SUPPORTED_LOCALES, SOURCE_LOCALE  # noqa: E402
from import_translations import build_android_maps, parse_ios_cn  # noqa: E402

try:
    from import_translations import ZH_L10N  # noqa: E402
except ImportError:
    ZH_L10N = REPO / "ios_cn/SecretSnap/Core/Localization/L10n.swift"


def load_catalog() -> dict:
    return json.loads(CATALOG_PATH.read_text(encoding="utf-8"))


def save_catalog(catalog: dict) -> None:
    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def english_value(entry: dict) -> str:
    return (
        entry.get("localizations", {})
        .get(SOURCE_LOCALE, {})
        .get("stringUnit", {})
        .get("value", "")
    )


def locale_value(entry: dict, locale: str) -> str:
    return (
        entry.get("localizations", {})
        .get(locale, {})
        .get("stringUnit", {})
        .get("value", "")
    )


def set_locale(entry: dict, locale: str, value: str, *, translated: bool) -> None:
    locs = entry.setdefault("localizations", {})
    locs[locale] = {
        "stringUnit": {
            "state": "translated" if translated else "needs_review",
            "value": value,
        }
    }


def should_import(existing: dict | None, en: str, incoming: str) -> bool:
    if not incoming:
        return False
    if not existing:
        return True
    unit = existing.get("stringUnit", {})
    val = unit.get("value", "")
    if not val or val == en:
        return True
    return False


def fill_missing_locales(catalog: dict) -> int:
    strings = catalog["strings"]
    filled = 0
    for _key, entry in strings.items():
        en = english_value(entry).strip()
        if not en:
            set_locale(entry, SOURCE_LOCALE, _key, translated=True)
            en = _key
        for locale in SUPPORTED_LOCALES:
            if locale == SOURCE_LOCALE:
                continue
            if not locale_value(entry, locale).strip():
                set_locale(entry, locale, en, translated=False)
                filled += 1
    return filled


def import_android_translations(catalog: dict) -> dict[str, int]:
    strings = catalog["strings"]
    ios_keys = set(strings.keys())
    ios_en = {k: english_value(v) for k, v in strings.items() if english_value(v)}
    android_maps = build_android_maps(ios_keys, ios_en)
    stats: dict[str, int] = {}

    zh_cn: dict[str, str] = {}
    if ZH_L10N.exists():
        zh_cn = parse_ios_cn()

    for key, entry in strings.items():
        en = english_value(entry)
        locs = entry.setdefault("localizations", {})

        if key in zh_cn and should_import(locs.get("zh-Hans"), en, zh_cn[key]):
            set_locale(entry, "zh-Hans", zh_cn[key], translated=True)
            stats["zh-Hans"] = stats.get("zh-Hans", 0) + 1

        for locale, amap in android_maps.items():
            if key in amap and should_import(locs.get(locale), en, amap[key]):
                set_locale(entry, locale, amap[key], translated=True)
                stats[locale] = stats.get(locale, 0) + 1

    return stats


def export_master_csv(catalog: dict) -> None:
    strings = catalog["strings"]
    MASTER_CSV.parent.mkdir(parents=True, exist_ok=True)
    locales = [SOURCE_LOCALE] + [loc for loc in SUPPORTED_LOCALES if loc != SOURCE_LOCALE]
    with MASTER_CSV.open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["key"] + locales)
        for key in sorted(strings.keys()):
            entry = strings[key]
            row = [key]
            for loc in locales:
                val = locale_value(entry, loc)
                en = english_value(entry)
                state = (
                    entry.get("localizations", {})
                    .get(loc, {})
                    .get("stringUnit", {})
                    .get("state", "missing")
                )
                if val and (loc == SOURCE_LOCALE or (state == "translated" and val != en)):
                    row.append(val)
                else:
                    row.append("")
            writer.writerow(row)
    REVIEW_CSV.parent.mkdir(parents=True, exist_ok=True)
    REVIEW_CSV.write_bytes(MASTER_CSV.read_bytes())


def import_master_csv(catalog: dict) -> int:
    if not MASTER_CSV.exists():
        print(f"No CSV at {MASTER_CSV}")
        return 0
    strings = catalog["strings"]
    updated = 0
    with MASTER_CSV.open(encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        locales = [h for h in reader.fieldnames or [] if h != "key"]
        for row in reader:
            key = row.get("key", "").strip()
            if not key:
                continue
            if key not in strings:
                strings[key] = {"extractionState": "manual", "localizations": {}}
            entry = strings[key]
            en = english_value(entry)
            for loc in locales:
                val = (row.get(loc) or "").strip()
                if not val:
                    continue
                translated = loc == SOURCE_LOCALE or val != en
                set_locale(entry, loc, val, translated=translated)
                updated += 1
    return updated


def gap_report(catalog: dict) -> dict[str, list[str]]:
    strings = catalog["strings"]
    gaps: dict[str, list[str]] = {loc: [] for loc in SUPPORTED_LOCALES}
    for key, entry in strings.items():
        en = english_value(entry)
        if not en.strip():
            gaps[SOURCE_LOCALE].append(key)
        for loc in SUPPORTED_LOCALES:
            val = locale_value(entry, loc).strip()
            if not val:
                gaps[loc].append(key)
    return gaps


def print_report(catalog: dict) -> int:
    gaps = gap_report(catalog)
    total_missing = 0
    strings = catalog["strings"]
    print(f"Catalog keys: {len(strings)}")
    print(f"Supported locales: {len(SUPPORTED_LOCALES)}")
    for loc in SUPPORTED_LOCALES:
        missing = gaps[loc]
        untranslated = 0
        for key in strings:
            if loc == SOURCE_LOCALE:
                continue
            val = locale_value(strings[key], loc)
            en = english_value(strings[key])
            if val and val == en:
                untranslated += 1
        total_missing += len(missing)
        print(
            f"  {loc}: empty={len(missing)} "
            f"english-fallback={untranslated}"
        )
    return total_missing


def main() -> int:
    parser = argparse.ArgumentParser(description="Sync iOS String Catalog with Android/CSV")
    parser.add_argument("--import-android", action="store_true")
    parser.add_argument("--fill-missing", action="store_true")
    parser.add_argument("--export-csv", action="store_true")
    parser.add_argument("--import-csv", action="store_true")
    parser.add_argument("--report", action="store_true")
    args = parser.parse_args()

    if not any(
        [args.import_android, args.fill_missing, args.export_csv, args.import_csv, args.report]
    ):
        args.import_android = True
        args.fill_missing = True
        args.export_csv = True
        args.report = True

    catalog = load_catalog()

    if args.import_android:
        stats = import_android_translations(catalog)
        print("Imported from Android:")
        for loc in sorted(stats):
            print(f"  {loc}: {stats[loc]} keys")

    if args.import_csv:
        n = import_master_csv(catalog)
        print(f"Imported {n} cells from {MASTER_CSV}")

    if args.fill_missing:
        n = fill_missing_locales(catalog)
        print(f"Filled {n} empty locale slots (English fallback, needs_review)")

    save_catalog(catalog)

    if args.export_csv:
        export_master_csv(catalog)
        print(f"Wrote {MASTER_CSV}")

    exit_code = 0
    if args.report:
        missing = print_report(catalog)
        if missing:
            exit_code = 1
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
