"""App Store Connect locale metadata for ASO listing markdown generation."""

from __future__ import annotations

# Chinese display names for filenames: {code}-{中文名}.md
LOCALE_ZH: dict[str, str] = {
    "en": "英语美国",
    "zh-Hans": "简体中文",
    "zh-Hant": "繁体中文",
    "ja": "日语",
    "ko": "韩语",
    "de": "德语",
    "fr": "法语",
    "es": "西班牙语",
    "pt": "葡萄牙语巴西",
    "it": "意大利语",
    "ru": "俄语",
    "uk": "乌克兰语",
    "vi": "越南语",
    "th": "泰语",
    "hi": "北印度语",
    "bn": "孟加拉语",
    "ta": "泰米尔语",
    "te": "泰卢固语",
    "kn": "坎纳达语",
    "ml": "马拉雅拉姆语",
    "mr": "马拉地语",
    "gu": "古吉拉特语",
    "pa": "旁遮普语",
    "or": "奥里亚语",
    "pl": "波兰语",
    "nl": "荷兰语",
    "cs": "捷克语",
    "sk": "斯洛伐克语",
    "sl": "斯洛文尼亚语",
    "hr": "克罗地亚语",
    "ro": "罗马尼亚语",
    "hu": "匈牙利语",
    "el": "希腊语",
    "sv": "瑞典语",
    "da": "丹麦语",
    "fi": "芬兰语",
    "nb": "挪威语",
    "ca": "加泰罗尼亚语",
    "tr": "土耳其语",
    "ms": "马来语",
    "id": "印度尼西亚语",
}

# YAML locale key → filename prefix (App Store Connect regional code when needed)
FILE_CODE: dict[str, str] = {
    "en": "en-US",
}

# App Store Connect localization label shown in the generated markdown header
ASC_LOCALE: dict[str, str] = {
    "en": "English (U.S.) — Primary",
    "zh-Hans": "Chinese (Simplified)",
    "zh-Hant": "Chinese (Traditional)",
    "ja": "Japanese",
    "ko": "Korean",
    "de": "German",
    "fr": "French",
    "es": "Spanish",
    "pt": "Portuguese (Brazil)",
    "it": "Italian",
    "ru": "Russian",
    "uk": "Ukrainian",
    "vi": "Vietnamese",
    "th": "Thai",
    "hi": "Hindi",
    "bn": "Bengali",
    "ta": "Tamil",
    "te": "Telugu",
    "kn": "Kannada",
    "ml": "Malayalam",
    "mr": "Marathi",
    "gu": "Gujarati",
    "pa": "Punjabi",
    "or": "Odia",
    "pl": "Polish",
    "nl": "Dutch",
    "cs": "Czech",
    "sk": "Slovak",
    "sl": "Slovenian",
    "hr": "Croatian",
    "ro": "Romanian",
    "hu": "Hungarian",
    "el": "Greek",
    "sv": "Swedish",
    "da": "Danish",
    "fi": "Finnish",
    "nb": "Norwegian",
    "ca": "Catalan",
    "tr": "Turkish",
    "ms": "Malay",
    "id": "Indonesian",
}

# App Store Connect dropdown order: Primary first, then English-name alphabetical.
# https://developer.apple.com/help/app-store-connect/reference/app-store-localizations/
ASC_LOCALE_ORDER: list[str] = [
    "en",
    "bn",
    "ca",
    "zh-Hans",
    "zh-Hant",
    "hr",
    "cs",
    "da",
    "nl",
    "fi",
    "fr",
    "de",
    "el",
    "gu",
    "hi",
    "hu",
    "id",
    "it",
    "ja",
    "kn",
    "ko",
    "ms",
    "ml",
    "mr",
    "nb",
    "or",
    "pl",
    "pt",
    "pa",
    "ro",
    "ru",
    "sk",
    "sl",
    "es",
    "sv",
    "ta",
    "te",
    "th",
    "tr",
    "uk",
    "vi",
]

# Order for ASO-LOCALE-INDEX.md (matches iOS/languages.yml priority)
LOCALE_ORDER: list[str] = [
    "en", "zh-Hans", "zh-Hant", "ja", "ko",
    "de", "fr", "es", "pt", "it",
    "ru", "vi", "th",
    "hi", "bn", "pa", "mr", "ml",
    "ta", "te", "kn", "gu", "or",
    "pl", "nl", "cs", "hr", "ro",
    "sv", "sk", "sl", "uk", "el",
    "hu", "da", "fi", "nb", "ca",
    "tr", "ms", "id",
]

WEBSITE = "https://secretsnap.lubanlock.app"

KEEP_FILES = frozenset({
    "ASO-LOCALE-INDEX.md",
    "LAUNCH_CHECKLIST.md",
    "SUBMISSION_CHECKLIST.md",
    "ASO-LAUNCH-PACK.md",
    "app-store-reviewer-notes-审核备注.md",
    "README.md",
})


def listing_filename(locale_code: str) -> str:
    """Markdown filename: locale code + Chinese label, e.g. ja-日语.md"""
    file_code = FILE_CODE.get(locale_code, locale_code)
    return f"{file_code}-{LOCALE_ZH[locale_code]}.md"
