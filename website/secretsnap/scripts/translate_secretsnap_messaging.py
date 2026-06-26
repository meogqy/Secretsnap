#!/usr/bin/env python3
"""Translate SecretSnap-specific website copy into missing locales via LLM.

Reads English source from scripts/secretsnap_messaging.json, translates the 25
messaging keys for locales not yet present, merges into the JSON, then optionally
applies patches to locales/*.json.

Usage:
  python3 scripts/translate_secretsnap_messaging.py
  python3 scripts/translate_secretsnap_messaging.py --locale hi pl
  python3 scripts/translate_secretsnap_messaging.py --apply
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

import requests

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
MESSAGING_FILE = ROOT / "scripts" / "secretsnap_messaging.json"

sys.path.insert(0, str(REPO / "scripts"))
sys.path.insert(0, str(ROOT / "scripts"))

from locale_config import LOCALE_DISPLAY_NAMES, SUPPORTED_LOCALES  # noqa: E402

try:
    from load_env import load_root_dotenv  # noqa: E402
except ImportError:
    def load_root_dotenv(_path: Path) -> None:
        pass

load_root_dotenv(REPO)
BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
API_KEY = os.getenv("LAOZHANG_API_KEY") or ""
MODEL = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"

# Copy verbatim from English — not translated.
STATIC_FROM_EN = {
    "home.hero.appStoreSoon",
    "app.about_privacy_policy_url",
    "app.news_changelog_url",
    "app.settings_other_feedback_mail_emailaddress",
}

PLACEHOLDER_RE = re.compile(
    r"(<[^>]+>|\{\{[^}]+\}\}|https?://\S+|contact@[\w.-]+|<\d+>.*?</\d+>)"
)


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


def translate_payload(payload: dict[str, str], locale: str) -> dict[str, str]:
    lang = LOCALE_DISPLAY_NAMES.get(locale, locale)
    protected: dict[str, str] = {}
    flat_tokens: dict[str, str] = {}
    for key, value in payload.items():
        p, local = protect(value)
        protected[key] = p
        flat_tokens.update(local)

    body = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"Translate website marketing copy for SecretSnap (private encrypted photo vault app) "
                    f"into {lang}. Return ONLY a JSON object with the same keys as the input. "
                    "Rules: keep brand name 'SecretSnap' unchanged; preserve HTML tags like <strong>; "
                    "preserve placeholder tokens __PH0__, __PH1__, etc.; preserve URLs and email addresses; "
                    "use capture-first messaging (in-app camera, NOT importing from Photos library); "
                    "formal tone for legal/support strings; natural native phrasing, not word-for-word."
                ),
            },
            {"role": "user", "content": json.dumps(protected, ensure_ascii=False)},
        ],
        "temperature": 0.2,
    }
    r = requests.post(
        f"{BASE}/chat/completions",
        headers={"Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"},
        json=body,
        timeout=300,
    )
    r.raise_for_status()
    raw = r.json()["choices"][0]["message"]["content"].strip()
    if raw.startswith("```"):
        raw = re.sub(r"^```(?:json)?\s*", "", raw)
        raw = re.sub(r"\s*```$", "", raw)
    translated = json.loads(raw)
    if not isinstance(translated, dict):
        raise ValueError("Expected JSON object from model")
    return {key: restore(str(translated.get(key, "")), flat_tokens) for key in payload}


def main() -> int:
    parser = argparse.ArgumentParser(description="Translate secretsnap_messaging.json gaps")
    parser.add_argument("--locale", action="append", default=[], help="Locale code(s) only")
    parser.add_argument("--apply", action="store_true", help="Run apply_secretsnap_messaging.py after")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if not API_KEY:
        print("LAOZHANG_API_KEY missing in repo .env", file=sys.stderr)
        return 1

    data = json.loads(MESSAGING_FILE.read_text(encoding="utf-8"))
    keys: list[str] = data["keys"]
    locales: dict[str, dict[str, str]] = data["locales"]
    en_source = locales["en"]

    to_translate = args.locale or [loc for loc in SUPPORTED_LOCALES if loc not in locales]
    to_translate = [loc for loc in to_translate if loc != "en"]
    if not to_translate:
        print("All locales already present in secretsnap_messaging.json")
        return 0

    print(f"Translating {len(to_translate)} locale(s), {len(keys)} keys each")

    for locale in to_translate:
        payload = {key: en_source[key] for key in keys if key not in STATIC_FROM_EN}
        print(f"\n==> {locale} ({LOCALE_DISPLAY_NAMES.get(locale, locale)})")
        if args.dry_run:
            print(f"  would translate {len(payload)} keys")
            continue
        try:
            translated = translate_payload(payload, locale)
            for key in STATIC_FROM_EN:
                translated[key] = en_source[key]
            for key in keys:
                if key not in translated:
                    raise ValueError(f"Missing key in translation: {key}")
            locales[locale] = {key: translated[key] for key in keys}
            MESSAGING_FILE.write_text(
                json.dumps(data, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            print(f"  ✔ wrote {locale} to {MESSAGING_FILE.name}")
            time.sleep(0.5)
        except Exception as exc:
            print(f"  FAIL: {exc}", file=sys.stderr)
            return 1

    if args.apply and not args.dry_run:
        subprocess.run([sys.executable, str(ROOT / "scripts" / "apply_secretsnap_messaging.py")], check=True)

    print("\nDone.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
