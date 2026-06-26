#!/usr/bin/env python3
"""Apply gap-fill-overrides.json to Localizable.xcstrings and re-export master.csv."""

from __future__ import annotations

import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
OVERRIDES_PATH = ROOT / "data/translations/gap-fill-overrides.json"
MASTER_CSV = ROOT / "data/translations/master.csv"

from localization_config import SUPPORTED_LOCALES, SOURCE_LOCALE  # noqa: E402

# Keys whose English value is intentionally identical in every locale (format/brand).
UNIVERSAL_KEYS = {
    "appName",
    "%@",
    "%@%%",
    ".%@",
    "/%@",
    "%@ / %@",
    "%@ – %@",
    "·",
    "0.25x",
    "0.5x",
    "1x",
    "1.5x",
    "2x",
    "paywallPriceLifetime",
}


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
                elif val and loc != SOURCE_LOCALE and key in UNIVERSAL_KEYS:
                    row.append(val)
                else:
                    row.append("")
            writer.writerow(row)


def main() -> None:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    overrides = json.loads(OVERRIDES_PATH.read_text(encoding="utf-8"))
    strings = catalog["strings"]
    applied = 0

    for key, locale_map in overrides.items():
        if key not in strings:
            print(f"  skip unknown key: {key}")
            continue
        entry = strings[key]
        for locale, value in locale_map.items():
            if locale not in SUPPORTED_LOCALES:
                continue
            set_locale(entry, locale, value, translated=True)
            applied += 1

    # Mark universal / format keys as translated in all locales.
    for key, entry in strings.items():
        en = english_value(entry).strip()
        if key in UNIVERSAL_KEYS or (en and re.fullmatch(r"[%@0-9.\s–/×x]+", en)):
            for locale in SUPPORTED_LOCALES:
                if locale == SOURCE_LOCALE:
                    continue
                val = locale_value(entry, locale).strip() or en
                set_locale(entry, locale, val, translated=True)

    # Promote cognate loanwords that match English but are valid translations.
    LOANWORD_OK = {
        "ok", "audioBadge", "filterAudio", "filterMono", "filterNoir",
        "filterOriginal", "cropOriginal", "backup", "categoryApp",
        "decoyPasswordStatus", "details", "filter", "filterPicker",
        "filterPhotos", "filterVideos", "horizontal", "nameField",
        "no", "noteSection", "password", "pause", "tags", "tagsSection",
        "themeSystem", "version", "videoBadge", "videoPause", "videoSection",
        "albums", "recoveryRescueEmailPlaceholder", "settingsSubscription",
        "mediaKindAudio", "mediaKindPhoto", "mediaKindVideo",
        "footprintClusterCount", "timeoutOneMinute", "timeoutTwoMinutes",
        "timeoutFiveMinutes", "timeoutTenMinutes",
    }
    for key, entry in strings.items():
        if key not in LOANWORD_OK:
            continue
        en = english_value(entry).strip()
        for locale in SUPPORTED_LOCALES:
            if locale == SOURCE_LOCALE:
                continue
            val = locale_value(entry, locale).strip()
            if val:
                set_locale(entry, locale, val, translated=True)

    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    export_master_csv(catalog)
    print(f"Applied {applied} override cells")
    print(f"Wrote {CATALOG_PATH}")
    print(f"Wrote {MASTER_CSV}")


if __name__ == "__main__":
    main()
