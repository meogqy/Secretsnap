#!/usr/bin/env python3
"""Translate website locale JSON from en.json via LaoZhang/OpenAI-compatible API.

Usage:
  python3 scripts/translate_website_locales.py --locale zh-Hans --sections privacy,terms
  python3 scripts/translate_website_locales.py --all --sections privacy,terms,nav,footer,meta
  python3 scripts/translate_website_locales.py --all
"""

from __future__ import annotations

import argparse
import copy
import json
import os
import re
import sys
import time
from pathlib import Path
from typing import Any

import requests

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
sys.path.insert(0, str(REPO / "scripts"))
sys.path.insert(0, str(ROOT / "scripts"))

from locale_config import (  # noqa: E402
    LOCALE_DISPLAY_NAMES,
    SOURCE_LOCALE,
    SUPPORTED_LOCALES,
    TRANSLATION_SECTIONS,
)

try:
    from load_env import load_root_dotenv  # noqa: E402
except ImportError:
    def load_root_dotenv(_path: Path) -> None:
        pass

load_root_dotenv(REPO)
BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
API_KEY = os.getenv("LAOZHANG_API_KEY") or ""
MODEL = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"

EN_PATH = ROOT / "locales" / "en.json"
PLACEHOLDER_RE = re.compile(r"(<[^>]+>|\{\{[^}]+\}\}|https?://\S+|<\d+>.*?</\d+>|contact@lubanlock\.app)")


def protect(text: str) -> tuple[str, dict[str, str]]:
    tokens: dict[str, str] = {}

    def repl(m: re.Match[str]) -> str:
        key = f"__PH{len(tokens)}__"
        tokens[key] = m.group(0)
        return key

    return PLACEHOLDER_RE.sub(repl, text), tokens


def restore(text: str, tokens: dict[str, str]) -> str:
    for key, val in tokens.items():
        text = text.replace(key, val)
    return text


def walk_strings(obj: Any, fn) -> Any:
    if isinstance(obj, dict):
        return {k: walk_strings(v, fn) for k, v in obj.items()}
    if isinstance(obj, list):
        return [walk_strings(v, fn) for v in obj]
    if isinstance(obj, str):
        return fn(obj)
    return obj


def protect_tree(obj: Any) -> tuple[Any, dict[str, str]]:
    tokens: dict[str, str] = {}

    def walk(value: Any) -> Any:
        if isinstance(value, dict):
            return {key: walk(child) for key, child in value.items()}
        if isinstance(value, list):
            return [walk(child) for child in value]
        if isinstance(value, str):
            protected, local = protect(value)
            for key, token in local.items():
                if key not in tokens:
                    tokens[key] = token
            return protected
        return value

    return walk(obj), tokens


def translate_section(section: dict[str, Any], locale: str) -> dict[str, Any]:
    lang = LOCALE_DISPLAY_NAMES.get(locale, locale)
    payload_obj, flat_tokens = protect_tree(section)
    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"Translate website copy for SecretSnap (private encrypted photo vault) into {lang}. "
                    "Preserve JSON structure exactly. Keep brand name 'SecretSnap', URLs, email addresses, "
                    "HTML tags like <strong>, placeholder tokens __PH0__, and <1>...</1> link markers unchanged. "
                    "Legal pages: formal, accurate, App Store appropriate. "
                    "Return ONLY valid JSON matching the input structure."
                ),
            },
            {"role": "user", "content": json.dumps(payload_obj, ensure_ascii=False)},
        ],
        "temperature": 0.2,
    }
    r = requests.post(
        f"{BASE}/chat/completions",
        headers={"Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"},
        json=payload,
        timeout=300,
    )
    r.raise_for_status()
    raw = r.json()["choices"][0]["message"]["content"].strip()
    if raw.startswith("```"):
        raw = re.sub(r"^```(?:json)?\s*", "", raw)
        raw = re.sub(r"\s*```$", "", raw)
    translated = json.loads(raw)
    return walk_strings(translated, lambda s: restore(s, flat_tokens) if isinstance(s, str) else s)


def main() -> int:
    parser = argparse.ArgumentParser(description="Translate website locales from en.json")
    parser.add_argument("--locale", action="append", default=[])
    parser.add_argument("--all", action="store_true")
    parser.add_argument(
        "--sections",
        default=",".join(TRANSLATION_SECTIONS),
        help="Comma-separated top-level sections",
    )
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if not API_KEY:
        print("LAOZHANG_API_KEY missing in repo .env", file=sys.stderr)
        return 1

    locales = SUPPORTED_LOCALES if args.all else (args.locale or [])
    locales = [loc for loc in locales if loc != SOURCE_LOCALE]
    if not locales:
        print("Specify --locale CODE or --all", file=sys.stderr)
        return 1

    sections = [s.strip() for s in args.sections.split(",") if s.strip()]
    en = json.loads(EN_PATH.read_text(encoding="utf-8"))

    for locale in locales:
        out_path = ROOT / "locales" / f"{locale}.json"
        existing = json.loads(out_path.read_text(encoding="utf-8")) if out_path.exists() else {}
        merged = copy.deepcopy(existing)
        print(f"\n==> {locale}")
        for section in sections:
            if section not in en:
                print(f"  skip unknown section: {section}")
                continue
            print(f"  translating {section}…", end=" ", flush=True)
            if args.dry_run:
                print("(dry-run)")
                continue
            try:
                translated = translate_section(en[section], locale)
                merged[section] = translated
                out_path.write_text(json.dumps(merged, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
                print("ok")
                time.sleep(0.5)
            except Exception as exc:
                print(f"FAIL: {exc}")
                return 1
    print("\nDone. Run: python3 scripts/sync_locales.py")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
