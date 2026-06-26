#!/usr/bin/env python3
"""Fill missing cells in data/translations/master.csv via LLM batch translation.

Only translates cells that are empty or identical to the English source.
Preserves placeholders (%@, %lld, …), URLs, emoji, and newlines.

Usage:
  python3 scripts/translate_master_csv.py --locale ar --locale it
  python3 scripts/translate_master_csv.py --all-new   # it,tr,nl,id
  python3 scripts/translate_master_csv.py --all         # every locale with gaps
  python3 scripts/translate_master_csv.py --dry-run --all-new
"""

from __future__ import annotations

import argparse
import csv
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
from import_translations import build_android_maps  # noqa: E402

load_root_dotenv(REPO_ROOT)

MASTER_CSV = ROOT / "data/translations/master.csv"
CATALOG_PATH = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
API_KEY = os.getenv("LAOZHANG_API_KEY") or ""
MODEL = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"

NEW_LOCALES: list[str] = []

LOCALE_NAMES: dict[str, str] = {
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

PLACEHOLDER_RE = re.compile(
    r"%\d*\$?[@dfslld]|%\{|%\}|%@|%\d*d|%\d*f|%\d*ld|%\d*lld|%\d*s|{{[^}]+}}"
)

SKIP_KEYS = {
    "%@", "%@ / %@", "%@ – %@", "%@%", "%@%%", ".%@", "/%@",
    "0.25x", "0.5x", "1.5x", "1x", "2x", "·",
    "paywallPriceLifetime", "settingsSubscription", "recoveryRescueEmailPlaceholder",
}

# Brand / format keys — keep English in all locales.
INTENTIONAL_ENGLISH_KEYS = {
    "appName", "ok", "videoSpeed05", "videoSpeed10", "videoSpeed15", "videoSpeed20",
}


def load_master() -> tuple[list[str], list[dict[str, str]]]:
    with MASTER_CSV.open(encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        fieldnames = list(reader.fieldnames or [])
        rows = list(reader)
    return fieldnames, rows


def save_master(fieldnames: list[str], rows: list[dict[str, str]]) -> None:
    with MASTER_CSV.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def needs_translation(en: str, val: str) -> bool:
    if not en.strip():
        return False
    v = val.strip()
    return not v or v == en


def extract_placeholders(text: str) -> list[str]:
    return PLACEHOLDER_RE.findall(text)


def placeholders_preserved(source: str, translated: str) -> bool:
    src = extract_placeholders(source)
    if not src:
        return True
    dst = extract_placeholders(translated)
    return src == dst


def import_android_into_rows(rows: list[dict[str, str]], locales: list[str]) -> dict[str, int]:
    """Fill master.csv cells from Android where iOS key maps exist."""
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    strings = catalog["strings"]
    ios_keys = set(strings.keys())
    ios_en = {
        k: strings[k]["localizations"][SOURCE_LOCALE]["stringUnit"]["value"]
        for k in strings
        if strings[k].get("localizations", {}).get(SOURCE_LOCALE)
    }
    android_maps = build_android_maps(ios_keys, ios_en)
    stats = {loc: 0 for loc in locales}
    key_to_row = {r["key"]: r for r in rows}
    for loc in locales:
        amap = android_maps.get(loc, {})
        for key, val in amap.items():
            row = key_to_row.get(key)
            if not row:
                continue
            en = (row.get("en") or "").strip()
            if not en or not needs_translation(en, row.get(loc, "")):
                continue
            row[loc] = val
            stats[loc] += 1
    return stats


def translate_batch(texts: dict[str, str], locale: str) -> dict[str, str]:
    lang = LOCALE_NAMES.get(locale, locale)
    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "system",
                "content": (
                    f"You are a senior iOS localization specialist translating UI strings "
                    f"for SecretSnap, a private encrypted photo/video vault app, into {lang}.\n\n"
                    "Rules:\n"
                    "- Tone: concise, native mobile app style (like Apple Settings / Photos). Not mechanical.\n"
                    "- Security/biometric/crypto terms: use industry-standard {lang} iOS terminology.\n"
                    "- Keep EXACTLY unchanged: %@, %1$@, %2$@, %lld, %d, %ld, %f, {{var}}, URLs, emoji, \\n, HTML/Markdown.\n"
                    "- Do NOT translate brand name 'SecretSnap'.\n"
                    "- Buttons: short imperative (Save, Cancel, Delete style in target language).\n"
                    "- Avoid making strings much longer than English unless grammar requires it.\n"
                    "- Return ONLY a JSON object mapping each input key to its translation string."
                ),
            },
            {
                "role": "user",
                "content": json.dumps(texts, ensure_ascii=False),
            },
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
        raise ValueError(f"No JSON in response: {content[:300]}")
    return json.loads(m.group())


def pending_for_locale(
    rows: list[dict[str, str]], locale: str, *, only_keys: set[str] | None = None
) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    for row in rows:
        key = row["key"]
        if key in SKIP_KEYS or key in INTENTIONAL_ENGLISH_KEYS:
            continue
        if only_keys is not None and key not in only_keys:
            continue
        en = (row.get("en") or "").strip()
        if not en:
            continue
        if needs_translation(en, row.get(locale, "")):
            out.append((key, en))
    return out


def stats_report(rows: list[dict[str, str]], locales: list[str]) -> dict[str, dict[str, int]]:
    report: dict[str, dict[str, int]] = {}
    for loc in locales:
        pending = done = 0
        for row in rows:
            en = (row.get("en") or "").strip()
            if not en:
                continue
            val = (row.get(loc) or "").strip()
            if not val or val == en:
                pending += 1
            else:
                done += 1
        report[loc] = {"pending": pending, "done": done}
    return report


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--locale", action="append", default=[])
    parser.add_argument("--all-new", action="store_true", help="Translate it,tr,nl,id")
    parser.add_argument("--all", action="store_true", help="Translate all locales with gaps")
    parser.add_argument("--batch-size", type=int, default=25)
    parser.add_argument("--import-android", action="store_true", default=True)
    parser.add_argument("--no-import-android", action="store_false", dest="import_android")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument(
        "--accept-identical",
        action="store_true",
        help="Accept translations identical to English (e.g. Italian cognates)",
    )
    parser.add_argument(
        "--keys",
        default="",
        help="Comma-separated key filter (only translate these keys)",
    )
    args = parser.parse_args()
    only_keys = {k.strip() for k in args.keys.split(",") if k.strip()} or None

    if args.all_new:
        locales = NEW_LOCALES.copy()
    elif args.all:
        locales = [loc for loc in SUPPORTED_LOCALES if loc != SOURCE_LOCALE]
    elif args.locale:
        locales = args.locale
    else:
        locales = NEW_LOCALES.copy()

    fieldnames, rows = load_master()
    issues: list[str] = []

    if args.import_android:
        imp = import_android_into_rows(rows, locales)
        print("Imported from Android:")
        for loc in locales:
            print(f"  {loc}: +{imp.get(loc, 0)}")

    before = stats_report(rows, locales)

    if args.dry_run:
        print("\nDry run — pending after Android import:")
        for loc in locales:
            p = pending_for_locale(rows, loc)
            print(f"  {loc}: {len(p)} keys")
            for k, v in p[:5]:
                print(f"    {k}: {v[:60]}")
        return 0

    if not API_KEY:
        print("Set LAOZHANG_API_KEY in repo root .env", file=sys.stderr)
        return 1

    total_new: dict[str, int] = {loc: 0 for loc in locales}

    for locale in locales:
        pending = pending_for_locale(rows, locale, only_keys=only_keys)
        print(f"\n=== {locale} ({LOCALE_NAMES.get(locale, locale)}): {len(pending)} to translate ===")
        key_to_row = {r["key"]: r for r in rows}

        for i in range(0, len(pending), args.batch_size):
            chunk = dict(pending[i : i + args.batch_size])
            try:
                result = translate_batch(chunk, locale)
            except Exception as e:
                issues.append(f"{locale} batch {i // args.batch_size + 1}: {e}")
                print(f"  ERROR batch {i // args.batch_size + 1}: {e}")
                time.sleep(3)
                continue

            batch_ok = 0
            for key, val in result.items():
                if key not in key_to_row:
                    issues.append(f"{locale}/{key}: unknown key in LLM response")
                    continue
                en = chunk.get(key, "")
                if not isinstance(val, str) or not val.strip():
                    issues.append(f"{locale}/{key}: empty translation")
                    continue
                if not placeholders_preserved(en, val):
                    issues.append(f"{locale}/{key}: placeholder mismatch en={extract_placeholders(en)} got={extract_placeholders(val)}")
                    continue
                if val.strip() == en and not args.accept_identical:
                    issues.append(f"{locale}/{key}: translation identical to English")
                    continue
                key_to_row[key][locale] = val.strip()
                batch_ok += 1
                total_new[locale] += 1

            print(f"  batch {i // args.batch_size + 1}: {batch_ok}/{len(chunk)} accepted")
            time.sleep(1.2)

    save_master(fieldnames, rows)

    after = stats_report(rows, locales)
    print("\n========== Translation Statistics ==========")
    print(f"{'Locale':<10} {'New':>6} {'Done':>6} {'Remaining EN':>14}")
    for loc in locales:
        new = total_new[loc]
        done = after[loc]["done"]
        rem = after[loc]["pending"]
        print(f"{loc:<10} {new:>6} {done:>6} {rem:>14}")

    if issues:
        print(f"\n========== Issues ({len(issues)}) ==========")
        for item in issues[:50]:
            print(f"  • {item}")
        if len(issues) > 50:
            print(f"  … and {len(issues) - 50} more")

    return 0


if __name__ == "__main__":
    sys.exit(main())
