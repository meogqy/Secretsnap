#!/usr/bin/env python3
"""Export Android strings.xml into website/secretsnap/locales/*.json app sections.

Run once after adding new string keys to values/strings.xml, or when bootstrapping
the JSON → Android pipeline:

  python3 Android/scripts/bootstrap_app_locales.py

This merges (does not replace) the ``app`` object in each locale JSON file.
"""

from __future__ import annotations

import argparse
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ANDROID_DIR = SCRIPT_DIR.parent
REPO_ROOT = ANDROID_DIR.parent
LOCALES_DIR = REPO_ROOT / "website" / "lubanlock" / "locales"
ANDROID_RES = ANDROID_DIR / "app" / "src" / "main" / "res"

sys.path.insert(0, str(SCRIPT_DIR))
from locale_config import LOCALE_TO_ANDROID_FOLDER, SOURCE_LOCALE, SUPPORTED_LOCALES  # noqa: E402


def load_app_strings(locale: str) -> dict[str, str]:
    doc = load_locale_json(locale)
    app = doc.get("app", {})
    return app if isinstance(app, dict) else {}


def parse_strings_xml(path: Path) -> dict[str, str]:
    if not path.exists():
        return {}
    root = ET.parse(path).getroot()
    out: dict[str, str] = {}
    for el in root.findall("string"):
        name = el.attrib.get("name")
        if name and el.text is not None:
            out[name] = el.text
    return out


def load_locale_json(locale: str) -> dict:
    path = LOCALES_DIR / f"{locale}.json"
    if not path.exists():
        return {}
    return json.loads(path.read_text(encoding="utf-8"))


def save_locale_json(locale: str, data: dict) -> None:
    path = LOCALES_DIR / f"{locale}.json"
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def fill_missing_keys(dry_run: bool = False) -> int:
    en_strings = load_app_strings(SOURCE_LOCALE)
    filled_total = 0
    for locale in SUPPORTED_LOCALES:
        if locale == SOURCE_LOCALE:
            continue
        doc = load_locale_json(locale)
        app = doc.setdefault("app", {})
        filled = 0
        for key, value in en_strings.items():
            if key not in app:
                app[key] = value
                filled += 1
        if filled:
            filled_total += filled
            if not dry_run:
                doc["app"] = dict(sorted(app.items()))
                save_locale_json(locale, doc)
            print(f"  {locale}: filled {filled} missing keys from en")
    return filled_total


def main() -> int:
    parser = argparse.ArgumentParser(description="Bootstrap locale JSON app sections from Android strings.xml")
    parser.add_argument(
        "--fill-missing",
        action="store_true",
        help="Copy en app values into other locales for keys not yet translated",
    )
    args = parser.parse_args()

    if args.fill_missing:
        print("Filling missing app keys from en.json …")
        fill_missing_keys()
        return 0
    folder_to_locale = {v: k for k, v in LOCALE_TO_ANDROID_FOLDER.items()}

    for folder, locale in folder_to_locale.items():
        strings_path = ANDROID_RES / folder / "strings.xml"
        strings = parse_strings_xml(strings_path)
        if not strings:
            print(f"  skip {locale}: no strings at {strings_path.relative_to(REPO_ROOT)}")
            continue

        doc = load_locale_json(locale)
        existing_app = doc.get("app", {})
        merged_app = {**existing_app, **strings}
        doc["app"] = dict(sorted(merged_app.items()))
        save_locale_json(locale, doc)
        added = len(strings) - len(set(existing_app.keys()) & set(strings.keys()))
        print(
            f"  {locale}: {len(merged_app)} app keys "
            f"({len(strings)} from Android, {added} new)"
        )

    en_doc = load_locale_json(SOURCE_LOCALE)
    en_keys = set(en_doc.get("app", {}).keys())
    print(f"\nSource locale '{SOURCE_LOCALE}' defines {len(en_keys)} app string keys.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
