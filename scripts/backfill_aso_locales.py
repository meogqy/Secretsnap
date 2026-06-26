#!/usr/bin/env python3
"""Backfill missing locales in iOS/data/aso/store-metadata.yaml.

Mirrors the English copy as a placeholder for every locale declared in
ALL_41_LOCALES that is not yet present in the YAML. Existing translations
are preserved untouched.

The placeholder copy is intentionally English — i.e. identical to the
13 already-localised en entry — so that:

  * `sync_fastlane_metadata.py` can immediately emit Fastlane folders
    for all 41 locales with no missing-file warnings.
  * The Translation team has a complete skeleton in the YAML they can
    fill in later, without ever needing to add or remove locale blocks.
  * App Store Connect won't reject the upload for missing locales —
    Apple only validates locales you actually enable on the listing.

A `market_profile: needs_translation` marker is set on every backfilled
block so marketing can grep for them.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Any

try:
    import yaml
except ImportError as exc:  # pragma: no cover
    print("error: PyYAML is required (pip install pyyaml)", file=sys.stderr)
    raise SystemExit(1) from exc


ROOT = Path(__file__).resolve().parents[1]
YAML_PATH = ROOT / "iOS/data/aso/store-metadata.yaml"

# All 41 LTR locales from docs/languages.md, in priority order.
ALL_41_LOCALES = (
    "en", "zh-Hans", "zh-Hant", "ja", "ko",
    "de", "fr", "es", "pt", "it",
    "ru", "vi", "th",
    "hi", "bn", "pa", "mr", "ml",
    "ta", "te", "kn", "gu", "or",
    "pl", "nl", "cs", "hr", "ro",
    "sv", "sk", "sl", "uk", "el",
    "hu", "da", "fi", "nb", "ca",
    "tr", "ms", "id",
)

# Display name + native script for each locale, used in `display_name`
# and `language_name_native` so that localisers can find their block.
LOCALE_NAMES: dict[str, dict[str, str]] = {
    "en":     {"display": "English",                "native": "English"},
    "zh-Hans":{"display": "Simplified Chinese",      "native": "简体中文"},
    "zh-Hant":{"display": "Traditional Chinese",     "native": "繁體中文"},
    "ja":     {"display": "Japanese",               "native": "日本語"},
    "ko":     {"display": "Korean",                 "native": "한국어"},
    "de":     {"display": "German",                 "native": "Deutsch"},
    "fr":     {"display": "French",                 "native": "Français"},
    "es":     {"display": "Spanish",                "native": "Español"},
    "pt":     {"display": "Portuguese (Brazil)",     "native": "Português"},
    "it":     {"display": "Italian",                "native": "Italiano"},
    "ru":     {"display": "Russian",                "native": "Русский"},
    "vi":     {"display": "Vietnamese",             "native": "Tiếng Việt"},
    "th":     {"display": "Thai",                   "native": "ภาษาไทย"},
    "hi":     {"display": "Hindi",                  "native": "हिन्दी"},
    "bn":     {"display": "Bengali",                "native": "বাংলা"},
    "pa":     {"display": "Punjabi",                "native": "ਪੰਜਾਬੀ"},
    "mr":     {"display": "Marathi",                "native": "मराठी"},
    "ml":     {"display": "Malayalam",              "native": "മലയാളം"},
    "ta":     {"display": "Tamil",                  "native": "தமிழ்"},
    "te":     {"display": "Telugu",                 "native": "తెలుగు"},
    "kn":     {"display": "Kannada",                "native": "ಕನ್ನಡ"},
    "gu":     {"display": "Gujarati",               "native": "ગુજરાતી"},
    "or":     {"display": "Odia",                   "native": "ଓଡ଼ିଆ"},
    "pl":     {"display": "Polish",                 "native": "Polski"},
    "nl":     {"display": "Dutch",                  "native": "Nederlands"},
    "cs":     {"display": "Czech",                  "native": "Čeština"},
    "hr":     {"display": "Croatian",               "native": "Hrvatski"},
    "ro":     {"display": "Romanian",               "native": "Română"},
    "sv":     {"display": "Swedish",                "native": "Svenska"},
    "sk":     {"display": "Slovak",                 "native": "Slovenčina"},
    "sl":     {"display": "Slovenian",              "native": "Slovenščina"},
    "uk":     {"display": "Ukrainian",              "native": "Українська"},
    "el":     {"display": "Greek",                  "native": "Ελληνικά"},
    "hu":     {"display": "Hungarian",              "native": "Magyar"},
    "da":     {"display": "Danish",                 "native": "Dansk"},
    "fi":     {"display": "Finnish",                "native": "Suomi"},
    "nb":     {"display": "Norwegian Bokmål",       "native": "Norsk Bokmål"},
    "ca":     {"display": "Catalan",                "native": "Català"},
    "tr":     {"display": "Turkish",                "native": "Türkçe"},
    "ms":     {"display": "Malay",                  "native": "Bahasa Melayu"},
    "id":     {"display": "Indonesian",             "native": "Bahasa Indonesia"},
}


def build_placeholder(en_block: dict[str, Any], code: str) -> dict[str, Any]:
    """Build a placeholder locale block by copying the English copy verbatim.

    The placeholder is *English text*. The marketing team will overwrite
    with native copy later; the structure stays identical so the Fastlane
    sync script emits well-formed files immediately.
    """
    placeholder = {
        "display_name": LOCALE_NAMES[code]["display"],
        "language_name_native": LOCALE_NAMES[code]["native"],
        "market_profile": "needs_translation",
        "title": en_block.get("title", "SecretSnap"),
        "subtitle": en_block.get("subtitle", ""),
        "promotional_text": en_block.get("promotional_text", ""),
        "description": en_block.get("description", ""),
        "keywords": en_block.get("keywords", ""),
        "whats_new": en_block.get("whats_new", ""),
        "screenshot_captions": en_block.get("screenshot_captions", []),
    }
    return placeholder


def backfill(dry: bool = False) -> int:
    if not YAML_PATH.exists():
        print(f"error: {YAML_PATH} not found", file=sys.stderr)
        return 2

    raw = YAML_PATH.read_text(encoding="utf-8")
    data = yaml.safe_load(raw)

    locales: dict[str, Any] = data.setdefault("locales", {})
    existing = set(locales.keys())
    if "en" not in existing:
        print("error: YAML has no `en` block to copy from", file=sys.stderr)
        return 2
    en_block = locales["en"]

    missing = [loc for loc in ALL_41_LOCALES if loc not in existing]
    print(f"📝 source: {YAML_PATH.relative_to(ROOT)}")
    print(f"📊 already present: {len(existing)} locale(s)")
    print(f"➕ backfilling:     {len(missing)} locale(s) "
          f"({', '.join(missing) or 'none'})")
    print()

    if not missing:
        print("✅ nothing to do")
        return 0

    for code in missing:
        locales[code] = build_placeholder(en_block, code)
        print(f"  · {code:<10s} placeholder from en "
              f"({LOCALE_NAMES[code]['display']})")

    if dry:
        print()
        print("✅ dry run complete")
        return 0

    # Round-trip via yaml.safe_dump to keep style consistent with the
    # rest of the file (no quotes around unicode, block style for |-, etc.).
    YAML_PATH.write_text(
        yaml.safe_dump(data, allow_unicode=True, sort_keys=False, width=4096),
        encoding="utf-8",
    )
    print()
    print("✅ backfill complete")
    print(f"   {len(missing)} new locale block(s) added as English placeholders")
    print(f"   run sync_fastlane_metadata.py to refresh fastlane/metadata/")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--dry-run", action="store_true",
                    help="report what would change without writing")
    args = ap.parse_args()
    return backfill(dry=args.dry_run)


if __name__ == "__main__":
    sys.exit(main())