#!/usr/bin/env python3
"""Export iOS Localizable.xcstrings translations to Android values-*/strings.xml."""

from __future__ import annotations

import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
CATALOG = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
ANDROID_RES = REPO / "Android/app/src/main/res"
BASE_STRINGS = ANDROID_RES / "values/strings.xml"

# Mirror import_translations.py
from import_translations import (  # noqa: E402
    MANUAL_ANDROID_TO_IOS,
    android_format_to_ios,
    build_android_maps,
    guess_ios_key,
    norm,
    parse_android_strings,
)

from localization_config import IOS_TO_ANDROID_FOLDER  # noqa: E402


def ios_format_to_android(ios_val: str, android_en: str) -> str:
    """Map iOS placeholders to Android numbered placeholders using English template."""
    android_slots = re.findall(r"%[0-9]+\$[ds]", android_en)
    out = ios_val
    for slot in android_slots:
        for token in ("%lld", "%@", "%d"):
            if token in out:
                out = out.replace(token, slot, 1)
                break
    out = out.replace("'", "\\'")
    return out


def escape_xml(text: str) -> str:
    return (
        text.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
    )


def build_android_to_ios(ios_keys: set[str], ios_en: dict[str, str]) -> dict[str, str]:
    android_en = parse_android_strings(BASE_STRINGS)
    en_val_to_ios: dict[str, str] = {}
    for ik, iv in ios_en.items():
        en_val_to_ios[norm(iv)] = ik

    mapping: dict[str, str] = {}
    for akey, aval in android_en.items():
        ios_key = guess_ios_key(akey, ios_keys)
        if not ios_key:
            ios_key = en_val_to_ios.get(norm(android_format_to_ios(aval)))
        if ios_key:
            mapping[akey] = ios_key
    return mapping


def collect_ios_translations(
    android_en: dict[str, str],
    a2i: dict[str, str],
    ios_l10n: dict[str, str],
    ios_en: dict[str, str],
) -> dict[str, str]:
    out: dict[str, str] = {}
    for akey, en_val in android_en.items():
        ios_key = a2i.get(akey)
        if not ios_key:
            continue
        ios_val = ios_l10n.get(ios_key, "")
        en_ios = ios_en.get(ios_key, "")
        if not ios_val or ios_val == en_ios:
            continue
        out[akey] = ios_format_to_android(ios_val, en_val)
    return out


def render_strings_xml(merged: dict[str, str], from_ios: int) -> str:
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        "<!--",
        "  Auto-generated from ios_en/SecretSnap/Resources/Localizable.xcstrings",
        "  Run: python3 scripts/export_android_strings.py",
        "  Merges with existing Android translations when present.",
        " -->",
        "",
        "<resources>",
        "",
    ]
    for akey in sorted(merged.keys()):
        lines.append(f'    <string name="{akey}">{escape_xml(merged[akey])}</string>')
    lines.extend(["", "</resources>", ""])
    return "\n".join(lines), from_ios, len(merged)


def main() -> None:
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    strings = catalog["strings"]
    ios_keys = set(strings.keys())
    ios_en = {
        k: strings[k]["localizations"]["en"]["stringUnit"]["value"]
        for k in strings
        if "en" in strings[k].get("localizations", {})
    }
    android_en = parse_android_strings(BASE_STRINGS)
    a2i = build_android_to_ios(ios_keys, ios_en)

    print(f"Android keys: {len(android_en)}, mapped to iOS: {len(a2i)}")

    for locale, folder in IOS_TO_ANDROID_FOLDER.items():
        ios_l10n = {
            k: strings[k].get("localizations", {})
            .get(locale, {})
            .get("stringUnit", {})
            .get("value", "")
            for k in strings
        }
        from_ios = collect_ios_translations(android_en, a2i, ios_l10n, ios_en)
        out_dir = ANDROID_RES / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        out_path = out_dir / "strings.xml"
        existing = parse_android_strings(out_path) if out_path.exists() else {}
        merged = {**existing, **from_ios}
        xml, ios_count, total = render_strings_xml(merged, len(from_ios))
        out_path.write_text(xml, encoding="utf-8")
        print(
            f"  {folder}: {total} strings ({ios_count} from iOS, "
            f"{len(existing)} kept) → {out_path.relative_to(REPO)}"
        )


if __name__ == "__main__":
    main()
