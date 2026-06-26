#!/usr/bin/env python3
"""Sync / export App Store metadata and cross-reference with Localizable.xcstrings.

Reads:
  - data/aso/store-metadata.yaml   — unified ASO copy (title, subtitle, description, keywords, …)
  - SecretSnap/Resources/Localizable.xcstrings
  - data/translations/master.csv   (optional, for UI key coverage)

Usage:
  python3 scripts/sync_aso_catalog.py --report
  python3 scripts/sync_aso_catalog.py --export-csv
  python3 scripts/sync_aso_catalog.py --export-json
  python3 scripts/sync_aso_catalog.py --compare-locales
  python3 scripts/sync_aso_catalog.py --validate
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from aso_metadata import ASO_MASTER, load_master  # noqa: E402
from localization_config import LOCALE_DISPLAY_NAMES, SUPPORTED_LOCALES  # noqa: E402
from sync_localization_catalog import CATALOG_PATH, load_catalog  # noqa: E402

MASTER_CSV = ROOT / "data/translations/master.csv"
EXPORT_CSV = ROOT / "data/aso/store-metadata-comparison.csv"
EXPORT_JSON = ROOT / "data/aso/store-metadata-export.json"

CORE_FIELDS = ("title", "subtitle", "description", "keywords")
ASO_FEATURE_KEYS = [
    "aboutTagline",
    "onboardingSlide1Subtitle",
    "onboardingSlide1Bullet1",
    "onboardingSlide1Bullet2",
    "onboardingSlide1Bullet3",
    "onboardingSlide2Bullet1",
    "onboardingSlide2Bullet2",
    "onboardingSlide3Bullet1",
    "onboardingSlide3Bullet3",
    "onboardingSlide3Bullet4",
    "intrusionAlert",
    "decoyPasswordSummary",
    "backupSummary",
    "importRestoreDescription",
    "paywallSubtitle",
    "paywallTry7DaysFree",
    "settingsSubscription",
]

LIMITS = {"subtitle": 30, "promotional_text": 170, "description": 4000, "keywords": 100}


def aso_locales(data: dict) -> list[str]:
    return sorted(data.get("locales", {}).keys())


def catalog_locale_coverage(catalog: dict, locale: str) -> tuple[int, int]:
    strings = catalog.get("strings", {})
    total = len(strings)
    translated = 0
    for entry in strings.values():
        locs = entry.get("localizations", {})
        loc_entry = locs.get(locale, {})
        val = (loc_entry.get("stringUnit") or {}).get("value", "").strip()
        if val:
            translated += 1
    return translated, total


def feature_key_coverage(catalog: dict, locale: str) -> list[str]:
    missing = []
    strings = catalog.get("strings", {})
    for key in ASO_FEATURE_KEYS:
        entry = strings.get(key)
        if not entry:
            missing.append(key)
            continue
        locs = entry.get("localizations", {})
        val = (locs.get(locale, {}).get("stringUnit") or {}).get("value", "").strip()
        if not val:
            missing.append(key)
    return missing


def print_report(data: dict, catalog: dict) -> int:
    locales = aso_locales(data)
    print(f"ASO master: {ASO_MASTER}")
    print(f"Locales in YAML: {len(locales)}")
    print(f"String catalog: {CATALOG_PATH}")
    print()

    issues = 0
    print(f"{'Locale':<10} {'Display':<28} {'Subtitle':>8} {'Desc':>8} {'KW':>6}  Catalog  ASO keys")
    print("-" * 90)
    for loc in locales:
        entry = data["locales"][loc]
        sub = entry.get("subtitle", "")
        desc = entry.get("description", "")
        kw = entry.get("keywords", "")
        sub_ok = len(sub) <= LIMITS["subtitle"]
        desc_ok = len(desc) <= LIMITS["description"]
        kw_ok = len(kw.replace(" ", "")) <= LIMITS["keywords"]
        if not (sub_ok and desc_ok and kw_ok):
            issues += 1
        cat_cov = ""
        if loc in SUPPORTED_LOCALES:
            t, tot = catalog_locale_coverage(catalog, loc)
            cat_cov = f"{t}/{tot}"
        missing_keys = feature_key_coverage(catalog, loc) if loc in SUPPORTED_LOCALES else []
        flag = ""
        if missing_keys:
            issues += 1
            flag = f" missing {len(missing_keys)} UI keys"
        print(
            f"{loc:<10} {(entry.get('display_name') or LOCALE_DISPLAY_NAMES.get(loc, loc)):<28} "
            f"{len(sub):>8} {len(desc):>8} {len(kw):>6}  {cat_cov:>7}  {flag}"
        )

    in_catalog_not_aso = sorted(set(SUPPORTED_LOCALES) - set(locales))
    if in_catalog_not_aso:
        print()
        print(f"Locales in xcstrings but not in ASO YAML: {', '.join(in_catalog_not_aso)}")
        print("  → Run generate_aso_assets.py to add storefront copy.")

    return 1 if issues else 0


def export_comparison_csv(data: dict) -> None:
    locales = aso_locales(data)
    EXPORT_CSV.parent.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, str]] = []
    for field in CORE_FIELDS + ("promotional_text",):
        row: dict[str, str] = {"field": field}
        for loc in locales:
            row[loc] = data["locales"][loc].get(field, "")
        rows.append(row)
    with EXPORT_CSV.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=["field"] + locales)
        writer.writeheader()
        writer.writerows(rows)
    print(f"Wrote {EXPORT_CSV} ({len(rows)} fields × {len(locales)} locales)")


def export_json(data: dict) -> None:
    EXPORT_JSON.parent.mkdir(parents=True, exist_ok=True)
    EXPORT_JSON.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {EXPORT_JSON}")


def print_locale_comparison(data: dict) -> None:
    locales = aso_locales(data)
    print("Side-by-side field lengths (easy scan for outliers):\n")
    header = f"{'field':<18}" + "".join(f"{loc:>10}" for loc in locales)
    print(header)
    print("-" * len(header))
    for field in CORE_FIELDS:
        line = f"{field:<18}"
        for loc in locales:
            val = data["locales"][loc].get(field, "")
            line += f"{len(val):>10}"
        print(line)


def validate_master(data: dict) -> list[str]:
    errors: list[str] = []
    locales = data.get("locales", {})
    if not locales:
        errors.append("No locales in store-metadata.yaml")
        return errors
    for loc, entry in locales.items():
        for field in CORE_FIELDS:
            if not (entry.get(field) or "").strip():
                errors.append(f"{loc}: empty required field '{field}'")
        sub = entry.get("subtitle", "")
        if len(sub) > LIMITS["subtitle"]:
            errors.append(f"{loc}: subtitle {len(sub)} chars (max {LIMITS['subtitle']})")
        promo = entry.get("promotional_text", "")
        if promo and len(promo) > LIMITS["promotional_text"]:
            errors.append(f"{loc}: promotional_text {len(promo)} chars (max {LIMITS['promotional_text']})")
        desc = entry.get("description", "")
        if len(desc) > LIMITS["description"]:
            errors.append(f"{loc}: description {len(desc)} chars (max {LIMITS['description']})")
        kw = (entry.get("keywords") or "").replace(" ", "")
        if len(kw) > LIMITS["keywords"]:
            errors.append(f"{loc}: keywords {len(kw)} chars (max {LIMITS['keywords']})")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="ASO store-metadata sync & xcstrings cross-reference")
    parser.add_argument("--report", action="store_true", help="Coverage + limit report")
    parser.add_argument("--export-csv", action="store_true", help="Field × locale spreadsheet")
    parser.add_argument("--export-json", action="store_true", help="JSON export for tooling")
    parser.add_argument("--compare-locales", action="store_true", help="Print char-length matrix")
    parser.add_argument("--validate", action="store_true", help="Required fields + ASC limits")
    args = parser.parse_args()

    if not any([args.report, args.export_csv, args.export_json, args.compare_locales, args.validate]):
        args.report = True
        args.validate = True

    if not ASO_MASTER.exists():
        print(f"Missing {ASO_MASTER}. Run migrate_aso.py or generate_aso_assets.py first.", file=sys.stderr)
        return 1

    data = load_master()
    catalog = load_catalog() if CATALOG_PATH.exists() else {"strings": {}}

    exit_code = 0
    if args.validate:
        errors = validate_master(data)
        if errors:
            print("Validation FAILED:")
            for e in errors:
                print(f"  - {e}")
            exit_code = 1
        else:
            print("Validation OK — all locales have core fields within ASC limits")

    if args.compare_locales:
        print_locale_comparison(data)
        print()

    if args.export_csv:
        export_comparison_csv(data)

    if args.export_json:
        export_json(data)

    if args.report:
        code = print_report(data, catalog)
        exit_code = max(exit_code, code)

    return exit_code


if __name__ == "__main__":
    raise SystemExit(main())
