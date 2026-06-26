"""Shared locale configuration for SecretSnap (website + Android).

Keep in sync with:
  - website/secretsnap/scripts/locale_config.py
  - iOS/scripts/localization_config.py
"""

from __future__ import annotations

SUPPORTED_LOCALES: list[str] = [
    "en",
    "zh-Hans",
    "zh-Hant",
    "ja",
    "ko",
    "de",
    "fr",
    "es",
    "pt",
    "it",
    "ru",
    "vi",
    "th",
]

SOURCE_LOCALE = "en"

# Website / catalog locale → Android res folder
LOCALE_TO_ANDROID_FOLDER: dict[str, str] = {
    "en": "values",
    "zh-Hans": "values-zh-rCN",
    "zh-Hant": "values-zh-rTW",
    "ja": "values-ja",
    "ko": "values-ko",
    "de": "values-de",
    "fr": "values-fr",
    "es": "values-es",
    "pt": "values-pt-rBR",
    "it": "values-it",
    "ru": "values-ru",
    "vi": "values-vi",
    "th": "values-th",
}

# AppCompat per-app locale tags (Android BCP-47)
LOCALE_TO_ANDROID_TAG: dict[str, str] = {
    "en": "en",
    "zh-Hans": "zh-CN",
    "zh-Hant": "zh-TW",
    "ja": "ja",
    "ko": "ko",
    "de": "de",
    "fr": "fr",
    "es": "es",
    "pt": "pt-BR",
    "it": "it",
    "ru": "ru",
    "vi": "vi",
    "th": "th",
}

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
}
