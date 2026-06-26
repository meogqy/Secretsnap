"""Central locale list for SecretSnap iOS ↔ website localization sync."""

from __future__ import annotations

import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts"))

from l10n.languages import (  # noqa: E402
    LANG_SWITCHER_LABELS,
    LOCALE_DISPLAY_NAMES,
    SOURCE_LOCALE,
    SUPPORTED_LOCALES,
)

# Retired codes — not in the 41-locale product matrix.
EXCLUDED_LOCALES: list[str] = [
    "pt-BR",  # renamed → pt
]

# Android res/values-* folder → iOS catalog locale (Android sync only).
ANDROID_FOLDER_TO_IOS: dict[str, str] = {
    "values": "en",
    "values-zh-rCN": "zh-Hans",
    "values-zh-rTW": "zh-Hant",
    "values-ja": "ja",
    "values-ko": "ko",
    "values-de": "de",
    "values-fr": "fr",
    "values-es": "es",
    "values-pt-rBR": "pt",
    "values-ru": "ru",
    "values-vi": "vi",
    "values-it": "it",
}

IOS_TO_ANDROID_FOLDER: dict[str, str] = {
    ios: folder
    for folder, ios in ANDROID_FOLDER_TO_IOS.items()
    if folder != "values"
}
