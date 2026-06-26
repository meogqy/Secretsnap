#!/usr/bin/env python3
"""
Batch-translate empty locales in Localizable.xcstrings via OpenAI-compatible chat API.

Uses LAOZHANG_API_KEY + LAOZHANG_BASE_URL from repo root .env (same as image script).

Example:
  python3 scripts/translate_catalog_llm.py --locale ja --limit 50 --dry-run
  python3 scripts/translate_catalog_llm.py --locale ko --priority paywall,onboarding
"""

from __future__ import annotations

import argparse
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
    "pt": "Portuguese",
    "ru": "Russian",
    "zh-Hans": "Simplified Chinese",
    "zh-Hant": "Traditional Chinese",
    "it": "Italian",
}


def needs_translation(entry: dict, locale: str, en: str) -> bool:
    unit = entry.get("localizations", {}).get(locale, {}).get("stringUnit", {})
    val = unit.get("value", "")
    state = unit.get("state", "missing")
    if state == "translated" and val and val != en:
        return False
    return True


def translate_batch(texts: dict[str, str], locale: str) -> dict[str, str]:
    lang = LOCALE_NAMES.get(locale, locale)
    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"You translate UI strings for a privacy vault iOS app into {lang}. "
                    "Keep placeholders like %lld, %@, %d unchanged. "
                    "Return ONLY a JSON object mapping keys to translations. "
                    "Tone: clear, trustworthy, App Store appropriate."
                ),
            },
            {
                "role": "user",
                "content": json.dumps(texts, ensure_ascii=False),
            },
        ],
        "temperature": 0.2,
    }
    r = requests.post(
        f"{BASE}/chat/completions",
        headers={"Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"},
        json=payload,
        timeout=120,
    )
    r.raise_for_status()
    content = r.json()["choices"][0]["message"]["content"]
    m = re.search(r"\{.*\}", content, re.DOTALL)
    if not m:
        raise ValueError(f"No JSON in response: {content[:200]}")
    return json.loads(m.group())


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--locale", required=True, choices=list(LOCALE_NAMES))
    parser.add_argument("--limit", type=int, default=40)
    parser.add_argument("--batch-size", type=int, default=20)
    parser.add_argument("--priority", default="", help="Comma prefixes, e.g. paywall,onboarding")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if not API_KEY and not args.dry_run:
        print("Set LAOZHANG_API_KEY in .env", file=sys.stderr)
        sys.exit(1)

    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    strings = catalog["strings"]
    prefixes = [p.strip() for p in args.priority.split(",") if p.strip()]

    pending: list[tuple[str, str]] = []
    for key in sorted(strings.keys()):
        if prefixes and not any(key.startswith(p) for p in prefixes):
            continue
        en = strings[key].get("localizations", {}).get("en", {}).get("stringUnit", {}).get("value", "")
        if not en:
            continue
        if needs_translation(strings[key], args.locale, en):
            pending.append((key, en))

    pending = pending[: args.limit]
    print(f"Pending {args.locale}: {len(pending)} keys")

    if args.dry_run:
        for k, v in pending[:10]:
            print(f"  {k}: {v[:60]}...")
        return

    updated = 0
    for i in range(0, len(pending), args.batch_size):
        chunk = dict(pending[i : i + args.batch_size])
        result = translate_batch(chunk, args.locale)
        for key, val in result.items():
            if key not in strings:
                continue
            strings[key].setdefault("localizations", {})[args.locale] = {
                "stringUnit": {"state": "translated", "value": val}
            }
            updated += 1
        print(f"Batch {i // args.batch_size + 1}: {len(result)} translations")
        time.sleep(1)

    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Updated {updated} keys in {CATALOG}")


if __name__ == "__main__":
    main()
