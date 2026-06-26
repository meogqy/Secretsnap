#!/usr/bin/env python3
"""[Legacy] LLM-translate App Store listings — superseded by generate_aso_listings.py.

Preferred workflow:
  1. Edit scripts/write_secretsnap_aso_metadata.py (or data/aso/store-metadata.yaml)
  2. python3 scripts/write_secretsnap_aso_metadata.py
  3. python3 scripts/generate_aso_listings.py

This script remains for optional LLM backfill of store-metadata.yaml locales.
"""

from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

import requests

ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = ROOT.parent
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(REPO_ROOT / "scripts"))
from load_env import load_root_dotenv  # noqa: E402

load_root_dotenv(REPO_ROOT)

BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
API_KEY = os.getenv("LAOZHANG_API_KEY") or ""
MODEL = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"

from aso_listing_locales import listing_filename  # noqa: E402

LOCALES = {
    "ja": "Japanese",
    "ko": "Korean",
    "zh-Hans": "Simplified Chinese",
    "de": "German",
    "th": "Thai",
    "vi": "Vietnamese",
    "fr": "French",
    "es": "Spanish",
    "pt": "Brazilian Portuguese",
    "ru": "Russian",
}

TEMPLATE = ROOT / "docs/launch/en-US-英语美国.md"
OUT_DIR = ROOT / "docs/launch"


def translate_listing(lang: str, content: str) -> str:
    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"You localize App Store Connect metadata for SecretSnap (private encrypted photo vault) "
                    f"into {lang}. Keep URLs, product IDs, and 'SecretSnap' brand name. "
                    f"Respect character limits: subtitle 30 chars, keywords 100 chars, promotional 170. "
                    f"Return ONLY the translated markdown, same structure as input."
                ),
            },
            {"role": "user", "content": content},
        ],
        "temperature": 0.3,
    }
    r = requests.post(
        f"{BASE}/chat/completions",
        headers={"Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"},
        json=payload,
        timeout=180,
    )
    r.raise_for_status()
    return r.json()["choices"][0]["message"]["content"].strip()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--locale", action="append", help="e.g. ja,ko (default: all)")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if not API_KEY and not args.dry_run:
        print("Set LAOZHANG_API_KEY in .env", file=sys.stderr)
        sys.exit(1)

    template = TEMPLATE.read_text(encoding="utf-8")
    targets = args.locale or list(LOCALES.keys())

    for code in targets:
        if code not in LOCALES:
            print(f"Unknown locale: {code}", file=sys.stderr)
            continue
        lang = LOCALES[code]
        filename = listing_filename(code)
        out_path = OUT_DIR / filename
        if args.dry_run:
            print(f"Would generate {out_path} ({lang})")
            continue
        print(f"Generating {filename} ({lang})…")
        translated = translate_listing(lang, template)
        if not translated.startswith("#"):
            translated = f"# App Store Listing — SecretSnap ({lang})\n\n{translated}"
        out_path.write_text(translated + "\n", encoding="utf-8")
        print(f"  Wrote {out_path}")


if __name__ == "__main__":
    main()
