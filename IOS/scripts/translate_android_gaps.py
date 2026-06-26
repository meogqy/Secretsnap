#!/usr/bin/env python3
"""Translate missing Android strings.xml keys via LaoZhang API.

Fills keys present in values/strings.xml but absent from values-*/strings.xml,
or whose value still equals the English base.

Usage:
  python3 scripts/translate_android_gaps.py --dry-run
  python3 scripts/translate_android_gaps.py --locale ja --locale ko
  python3 scripts/translate_android_gaps.py --all
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

import requests

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
sys.path.insert(0, str(REPO / "scripts"))
sys.path.insert(0, str(ROOT / "scripts"))

from load_env import load_root_dotenv  # noqa: E402
from localization_config import ANDROID_FOLDER_TO_IOS, SOURCE_LOCALE  # noqa: E402
from import_translations import parse_android_strings  # noqa: E402

load_root_dotenv(REPO)

ANDROID_RES = REPO / "Android/app/src/main/res"
BASE_STRINGS = ANDROID_RES / "values/strings.xml"
BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
API_KEY = os.getenv("LAOZHANG_API_KEY") or ""
MODEL = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"

LOCALE_NAMES = {
    "zh-Hans": "Simplified Chinese",
    "zh-Hant": "Traditional Chinese",
    "ja": "Japanese",
    "ko": "Korean",
    "de": "German",
    "fr": "French",
    "es": "Spanish",
    "pt": "Portuguese",
    "ru": "Russian",
    "vi": "Vietnamese",
    "it": "Italian",
}

SKIP_NAMES = {
    "about_privacy_policy_url",
    "about_terms_url",
    "about_website_url",
}

PLACEHOLDER_RE = re.compile(r"%[0-9]+\$[ds@f]|%[dfs@]|%\{|%\}")


def escape_xml(text: str) -> str:
    return (
        text.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
        .replace("'", "\\'")
    )


def placeholders_preserved(source: str, translated: str) -> bool:
    src = PLACEHOLDER_RE.findall(source)
    if not src:
        return True
    return src == PLACEHOLDER_RE.findall(translated)


def pending_keys(base: dict[str, str], locale_map: dict[str, str]) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    for name, en in base.items():
        if name in SKIP_NAMES:
            continue
        if not en.strip():
            continue
        cur = locale_map.get(name, "").strip()
        if not cur or cur == en:
            out.append((name, en))
    return out


def translate_batch(texts: dict[str, str], locale: str) -> dict[str, str]:
    lang = LOCALE_NAMES.get(locale, locale)
    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"Translate Android UI strings for SecretSnap (encrypted photo vault) into {lang}.\n"
                    "Rules:\n"
                    "- Keep Android placeholders EXACTLY: %1$s, %2$d, %1$d, %s, %d, etc.\n"
                    "- Keep URLs, brand 'SecretSnap', emoji, \\n unchanged.\n"
                    "- Concise native mobile style.\n"
                    "- Return ONLY JSON mapping each input key to translation."
                ),
            },
            {"role": "user", "content": json.dumps(texts, ensure_ascii=False)},
        ],
        "temperature": 0.15,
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
        raise ValueError(f"No JSON: {content[:200]}")
    return json.loads(m.group())


def write_strings_xml(path: Path, strings: dict[str, str]) -> None:
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        "<!--",
        "  Merged Android strings (base + LaoZhang gap fill)",
        "  Run: python3 scripts/translate_android_gaps.py",
        " -->",
        "",
        "<resources>",
        "",
    ]
    for name in sorted(strings):
        lines.append(f'    <string name="{name}">{escape_xml(strings[name])}</string>')
    lines.extend(["", "</resources>", ""])
    path.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--locale", action="append", default=[])
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--batch-size", type=int, default=20)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if args.all:
        locales = [loc for loc, _ in ANDROID_FOLDER_TO_IOS.items() if loc != "values"]
        ios_locales = [ANDROID_FOLDER_TO_IOS[f] for f in locales]
    elif args.locale:
        ios_locales = args.locale
    else:
        ios_locales = ["ja", "ko", "vi", "zh-Hant"]

    folder_by_ios = {v: k for k, v in ANDROID_FOLDER_TO_IOS.items()}
    base = parse_android_strings(BASE_STRINGS)

    if args.dry_run:
        for loc in ios_locales:
            folder = folder_by_ios.get(loc)
            if not folder:
                continue
            path = ANDROID_RES / folder / "strings.xml"
            existing = parse_android_strings(path) if path.exists() else {}
            pending = pending_keys(base, existing)
            print(f"{loc} ({folder}): {len(pending)} keys to translate")
            for k, v in pending[:5]:
                print(f"  {k}: {v[:60]}")
        return 0

    if not API_KEY:
        print("Set LAOZHANG_API_KEY in repo root .env", file=sys.stderr)
        return 1

    for loc in ios_locales:
        folder = folder_by_ios.get(loc)
        if not folder:
            print(f"Skip unknown locale {loc}")
            continue
        path = ANDROID_RES / folder / "strings.xml"
        existing = parse_android_strings(path) if path.exists() else {}
        pending = pending_keys(base, existing)
        print(f"\n=== {loc} ({folder}): {len(pending)} keys ===")
        if not pending:
            continue

        merged = dict(existing)
        accepted = 0
        for i in range(0, len(pending), args.batch_size):
            chunk = dict(pending[i : i + args.batch_size])
            try:
                result = translate_batch(chunk, loc)
            except Exception as e:
                print(f"  ERROR batch {i // args.batch_size + 1}: {e}")
                time.sleep(3)
                continue
            batch_ok = 0
            for key, val in result.items():
                if key not in chunk:
                    continue
                if not isinstance(val, str) or not val.strip():
                    continue
                en = chunk[key]
                if not placeholders_preserved(en, val):
                    print(f"  skip {key}: placeholder mismatch")
                    continue
                if val.strip() == en and loc not in ("de", "fr", "es", "pt", "it"):
                    # Allow cognates only for Romance/Germanic; force CJK translation
                    print(f"  skip {key}: identical to English")
                    continue
                merged[key] = val.strip()
                batch_ok += 1
                accepted += 1
            print(f"  batch {i // args.batch_size + 1}: {batch_ok}/{len(chunk)}")
            time.sleep(1.2)

        # Copy any still-missing as English fallback
        for name, en in base.items():
            if name not in merged and name not in SKIP_NAMES:
                merged[name] = en

        path.parent.mkdir(parents=True, exist_ok=True)
        write_strings_xml(path, merged)
        print(f"  Wrote {len(merged)} strings (+{accepted} translated) → {path.relative_to(REPO)}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
