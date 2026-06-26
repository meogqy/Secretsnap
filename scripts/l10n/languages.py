"""Canonical 41 LTR locales — aligned with iOS/languages.yml (single source of truth)."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LANGUAGES_YML = ROOT / "iOS" / "languages.yml"

SOURCE_LOCALE = "en"

# Native endonyms for language switchers (website i18n.js, in-app labels).
LANG_SWITCHER_LABELS: dict[str, str] = {
    "en": "English",
    "zh-Hans": "简体中文",
    "zh-Hant": "繁體中文",
    "ja": "日本語",
    "ko": "한국어",
    "de": "Deutsch",
    "fr": "Français",
    "es": "Español",
    "pt": "Português",
    "it": "Italiano",
    "ru": "Русский",
    "vi": "Tiếng Việt",
    "th": "ไทย",
    "hi": "हिन्दी",
    "bn": "বাংলা",
    "pa": "ਪੰਜਾਬੀ",
    "mr": "मराठी",
    "ml": "മലയാളം",
    "ta": "தமிழ்",
    "te": "తెలుగు",
    "kn": "ಕನ್ನಡ",
    "gu": "ગુજરાતી",
    "or": "ଓଡ଼ିଆ",
    "pl": "Polski",
    "nl": "Nederlands",
    "cs": "Čeština",
    "hr": "Hrvatski",
    "ro": "Română",
    "sv": "Svenska",
    "sk": "Slovenčina",
    "sl": "Slovenščina",
    "uk": "Українська",
    "el": "Ελληνικά",
    "hu": "Magyar",
    "da": "Dansk",
    "fi": "Suomi",
    "nb": "Norsk",
    "ca": "Català",
    "tr": "Türkçe",
    "ms": "Bahasa Melayu",
    "id": "Bahasa Indonesia",
}

# English names for scripts, docs, and LLM translation prompts.
LOCALE_DISPLAY_NAMES: dict[str, str] = {
    "en": "English",
    "zh-Hans": "Simplified Chinese",
    "zh-Hant": "Traditional Chinese",
    "ja": "Japanese",
    "ko": "Korean",
    "de": "German",
    "fr": "French",
    "es": "Spanish",
    "pt": "Portuguese",
    "it": "Italian",
    "ru": "Russian",
    "vi": "Vietnamese",
    "th": "Thai",
    "hi": "Hindi",
    "bn": "Bengali",
    "pa": "Punjabi",
    "mr": "Marathi",
    "ml": "Malayalam",
    "ta": "Tamil",
    "te": "Telugu",
    "kn": "Kannada",
    "gu": "Gujarati",
    "or": "Odia",
    "pl": "Polish",
    "nl": "Dutch",
    "cs": "Czech",
    "hr": "Croatian",
    "ro": "Romanian",
    "sv": "Swedish",
    "sk": "Slovak",
    "sl": "Slovenian",
    "uk": "Ukrainian",
    "el": "Greek",
    "hu": "Hungarian",
    "da": "Danish",
    "fi": "Finnish",
    "nb": "Norwegian Bokmål",
    "ca": "Catalan",
    "tr": "Turkish",
    "ms": "Malay",
    "id": "Indonesian",
}


def load_supported_locales() -> list[str]:
    """Parse the canonical locale list from iOS/languages.yml."""
    text = LANGUAGES_YML.read_text(encoding="utf-8")
    match = re.search(r"^all_languages:\s*&all_languages\s+(.+)$", text, re.M)
    if not match:
        raise RuntimeError(f"Could not parse all_languages from {LANGUAGES_YML}")
    locales = match.group(1).strip().split()
    if len(locales) != 41:
        raise RuntimeError(f"Expected 41 locales in {LANGUAGES_YML}, got {len(locales)}")
    return locales


SUPPORTED_LOCALES: list[str] = load_supported_locales()
