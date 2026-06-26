#!/usr/bin/env python3
"""Patch website/assets/i18n.js SUPPORTED_LANGS and LANG_LABELS from locale_config."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
I18N_JS = ROOT / "assets" / "i18n.js"

from locale_config import LANG_SWITCHER_LABELS, SUPPORTED_LOCALES  # noqa: E402


def js_string_array(items: list[str]) -> str:
    body = ",\n    ".join(f"'{item}'" for item in items)
    return f"[\n    {body}\n  ]"


def js_string_map(mapping: dict[str, str]) -> str:
    lines = []
    for key in SUPPORTED_LOCALES:
        value = mapping[key].replace("\\", "\\\\").replace("'", "\\'")
        lines.append(f"    '{key}': '{value}'")
    return "{\n" + ",\n".join(lines) + "\n  }"


def main() -> None:
    text = I18N_JS.read_text(encoding="utf-8")
    langs_block = js_string_array(SUPPORTED_LOCALES)
    labels_block = js_string_map(LANG_SWITCHER_LABELS)

    text, n1 = re.subn(
        r"var SUPPORTED_LANGS = \[[\s\S]*?\];",
        f"var SUPPORTED_LANGS = {langs_block};",
        text,
        count=1,
    )
    text, n2 = re.subn(
        r"var LANG_LABELS = \{[\s\S]*?\};",
        f"var LANG_LABELS = {labels_block};",
        text,
        count=1,
    )
    if n1 != 1 or n2 != 1:
        raise SystemExit("Could not patch SUPPORTED_LANGS or LANG_LABELS in i18n.js")

    I18N_JS.write_text(text, encoding="utf-8")
    print(f"Patched {I18N_JS.relative_to(ROOT)} ({len(SUPPORTED_LOCALES)} locales)")


if __name__ == "__main__":
    main()
