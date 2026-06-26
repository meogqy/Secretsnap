#!/usr/bin/env python3
"""Generate Android values-*/strings.xml from website/secretsnap/locales/*.json app sections.

Source of truth: ``locales/{locale}.json`` → ``app`` object (flat string key → value).

Usage:
  python3 Android/scripts/generate_strings_from_locales.py
  python3 Android/scripts/generate_strings_from_locales.py --check   # CI: fail if stale

English keys missing from a locale fall back to en.json app values.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ANDROID_DIR = SCRIPT_DIR.parent
REPO_ROOT = ANDROID_DIR.parent
LOCALES_DIR = REPO_ROOT / "website" / "lubanlock" / "locales"
ANDROID_RES = ANDROID_DIR / "app" / "src" / "main" / "res"
LOCALES_CONFIG_XML = ANDROID_RES / "xml" / "locales_config.xml"

sys.path.insert(0, str(SCRIPT_DIR))
from locale_config import LOCALE_TO_ANDROID_FOLDER, LOCALE_TO_ANDROID_TAG, SOURCE_LOCALE, SUPPORTED_LOCALES  # noqa: E402


def normalize_string(text: str) -> str:
    """Undo bootstrap JSON escaping artifacts before Android XML encoding."""
    text = text.replace('\\"', '"')
    text = text.replace("\\'", "'")
    return text


def to_positional_formats(text: str) -> str:
    """Android requires positional format args when a string has more than one."""
    if re.search(r"%\d+\$", text):
        return text
    specs = list(re.finditer(r"%(?:\d+\$)?([dfs])", text))
    if len(specs) <= 1:
        return text
    index = 0

    def repl(match: re.Match[str]) -> str:
        nonlocal index
        index += 1
        return f"%{index}${match.group(1)}"

    return re.sub(r"%(?:\d+\$)?([dfs])", repl, text)


def render_string_element(key: str, value: str) -> str:
    value = normalize_string(value)
    value = to_positional_formats(value)
    if "<" in value and ">" in value:
        safe = value.replace("]]>", "]]]]><![CDATA[>")
        return f'    <string name="{key}"><![CDATA[{safe}]]></string>\n'
    return f'    <string name="{key}">{escape_android_string(value)}</string>\n'


def render_strings_xml(locale: str, strings: dict[str, str]) -> str:
    header = f"""<?xml version="1.0" encoding="utf-8"?>
<!--
  Generated from website/secretsnap/locales/{locale}.json (app section).
  Do not edit by hand — run: python3 Android/scripts/generate_strings_from_locales.py
-->
<resources>
"""
    body = "".join(render_string_element(key, value) for key, value in sorted(strings.items()))
    return header + body + "\n</resources>\n"


def merge_with_fallback(locale: str, en_strings: dict[str, str]) -> dict[str, str]:
    loc_strings = load_app_strings(locale)
    merged = dict(en_strings)
    merged.update({k: v for k, v in loc_strings.items() if v.strip()})
    return merged


def escape_android_string(text: str) -> str:
    text = (
        text.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("\\", "\\\\")
        .replace("'", "\\'")
        .replace("\n", "\\n")
        .replace("\t", "\\t")
    )
    return text


def load_app_strings(locale: str) -> dict[str, str]:
    path = LOCALES_DIR / f"{locale}.json"
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    app = data.get("app")
    if not isinstance(app, dict):
        return {}
    return {k: str(v) for k, v in app.items() if isinstance(v, str)}


def render_locales_config_xml() -> str:
    tags = sorted(set(LOCALE_TO_ANDROID_TAG.values()))
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        "<!-- Generated from Android/scripts/locale_config.py. Do not edit by hand. -->",
        '<locale-config xmlns:android="http://schemas.android.com/apk/res/android">',
    ]
    for tag in tags:
        lines.append(f'    <locale android:name="{tag}"/>')
    lines.append("</locale-config>\n")
    return "\n".join(lines)


def generate_all() -> dict[str, str]:
    en_strings = load_app_strings(SOURCE_LOCALE)
    if not en_strings:
        raise SystemExit(
            f"No app strings in {LOCALES_DIR / f'{SOURCE_LOCALE}.json'}. "
            "Run: python3 Android/scripts/bootstrap_app_locales.py"
        )

    outputs: dict[str, str] = {}
    for locale in SUPPORTED_LOCALES:
        folder = LOCALE_TO_ANDROID_FOLDER[locale]
        merged = merge_with_fallback(locale, en_strings)
        out_path = ANDROID_RES / folder / "strings.xml"
        xml = render_strings_xml(locale, merged)
        outputs[str(out_path)] = xml

    outputs[str(LOCALES_CONFIG_XML)] = render_locales_config_xml()
    return outputs


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate Android strings from locale JSON")
    parser.add_argument(
        "--check",
        action="store_true",
        help="Exit 1 if generated files differ from disk (CI mode)",
    )
    args = parser.parse_args()

    outputs = generate_all()
    stale: list[str] = []

    for path_str, content in outputs.items():
        path = Path(path_str)
        if args.check:
            existing = path.read_text(encoding="utf-8") if path.exists() else ""
            if existing != content:
                stale.append(str(path.relative_to(REPO_ROOT)))
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8")
            print(f"  wrote {path.relative_to(REPO_ROOT)} ({content.count('<string name=')} strings)")

    if args.check:
        if stale:
            print("Stale strings.xml (regenerate with generate_strings_from_locales.py):", file=sys.stderr)
            for p in stale:
                print(f"  - {p}", file=sys.stderr)
            return 1
        print(f"All {len(outputs)} locale strings.xml files are up to date.")
        return 0

    print(f"\nGenerated {len(outputs)} strings.xml files from locale JSON.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
