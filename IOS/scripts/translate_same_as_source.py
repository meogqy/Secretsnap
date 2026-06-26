#!/usr/bin/env python3
"""Translate catalog keys still identical to English (Xcode 98% → 100%) via LaoZhang API."""

from __future__ import annotations

import json
import os
import re
import sys
import time
from pathlib import Path

import requests

ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = ROOT.parent
sys.path.insert(0, str(REPO_ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts"))
from load_env import load_root_dotenv  # noqa: E402
from localization_config import SUPPORTED_LOCALES, SOURCE_LOCALE  # noqa: E402

load_root_dotenv(REPO_ROOT)

CATALOG = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
API_KEY = os.getenv("LAOZHANG_API_KEY") or ""
MODEL = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"

LOCALE_NAMES = {
    "ja": "Japanese",
    "ko": "Korean",
    "de": "German",
    "th": "Thai",
    "vi": "Vietnamese",
    "fr": "French",
    "es": "Spanish",
    "pt": "Portuguese (Brazil)",
    "ru": "Russian",
    "zh-Hans": "Simplified Chinese",
    "zh-Hant": "Traditional Chinese",
    "it": "Italian",
}

# Brand / product names — keep English in all locales.
BRAND_KEYS = {"appName", "settingsSubscription"}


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


def set_locale(entry: dict, locale: str, value: str) -> None:
    entry.setdefault("localizations", {})[locale] = {
        "stringUnit": {"state": "translated", "value": value}
    }


def pending_for_locale(strings: dict, locale: str) -> list[tuple[str, str]]:
    pending: list[tuple[str, str]] = []
    for key, entry in sorted(strings.items()):
        if key in BRAND_KEYS:
            continue
        en = english_value(entry).strip()
        if not en:
            continue
        val = locale_value(entry, locale).strip()
        if val != en:
            continue
        pending.append((key, en))
    return pending


def translate_batch(texts: dict[str, str], locale: str) -> dict[str, str]:
    lang = LOCALE_NAMES[locale]
    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"You are a professional iOS UI translator for a private photo vault app. "
                    f"Translate each English string into {lang}. "
                    "Rules:\n"
                    "- Preserve every placeholder exactly: %@, %lld, %d, %1$@, %2$@, %@%%, etc.\n"
                    "- For pure format tokens (e.g. '%@', '0.5x', '1.0×'), return the same string.\n"
                    "- For 'name@example.com', localize naturally if the locale uses a different example format.\n"
                    "- Tone: professional, trustworthy, privacy-focused.\n"
                    "- Return ONLY a JSON object mapping keys to translated strings."
                ),
            },
            {"role": "user", "content": json.dumps(texts, ensure_ascii=False)},
        ],
        "temperature": 0.2,
    }
    r = requests.post(
        f"{BASE}/chat/completions",
        headers={"Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"},
        json=payload,
        timeout=180,
    )
    r.raise_for_status()
    content = r.json()["choices"][0]["message"]["content"]
    m = re.search(r"\{.*\}", content, re.DOTALL)
    if not m:
        raise ValueError(f"No JSON in response: {content[:300]}")
    return json.loads(m.group())


def main() -> None:
    if not API_KEY:
        print("Set LAOZHANG_API_KEY in repo root .env", file=sys.stderr)
        sys.exit(1)

    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    strings = catalog["strings"]
    batch_size = 25
    total_updated = 0

    for locale in SUPPORTED_LOCALES:
        if locale == SOURCE_LOCALE:
            continue
        pending = pending_for_locale(strings, locale)
        if not pending:
            print(f"{locale}: nothing to translate")
            continue
        print(f"{locale}: translating {len(pending)} same-as-English keys…")
        locale_updated = 0
        for i in range(0, len(pending), batch_size):
            chunk = dict(pending[i : i + batch_size])
            try:
                result = translate_batch(chunk, locale)
            except Exception as exc:
                print(f"  batch {i // batch_size + 1} failed: {exc}", file=sys.stderr)
                time.sleep(3)
                continue
            for key, val in result.items():
                if key not in strings or not str(val).strip():
                    continue
                set_locale(strings[key], locale, str(val))
                locale_updated += 1
            print(f"  batch {i // batch_size + 1}: applied {len(result)}")
            time.sleep(1.5)
        print(f"  {locale}: updated {locale_updated}")
        total_updated += locale_updated

    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Done. Total cells updated: {total_updated}")


if __name__ == "__main__":
    main()
