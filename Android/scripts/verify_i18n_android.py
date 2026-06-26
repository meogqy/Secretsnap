#!/usr/bin/env python3
"""Verify Android i18n: locale JSON parity + no hardcoded user-facing strings.

Checks:
  1. Every supported locale JSON has the same ``app`` keys as en.json
  2. Generated strings.xml matches locale JSON (--check via generate script)
  3. Kotlin/XML sources avoid hardcoded user-visible strings

Usage:
  python3 Android/scripts/verify_i18n_android.py
  python3 Android/scripts/verify_i18n_android.py --strict-hardcoded
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ANDROID_DIR = SCRIPT_DIR.parent
REPO_ROOT = ANDROID_DIR.parent
LOCALES_DIR = REPO_ROOT / "website" / "lubanlock" / "locales"
APP_SRC = ANDROID_DIR / "app" / "src" / "main"
KOTLIN_DIR = APP_SRC / "java"
RES_DIR = APP_SRC / "res"

sys.path.insert(0, str(SCRIPT_DIR))
from locale_config import SUPPORTED_LOCALES, SOURCE_LOCALE  # noqa: E402

# Allowed hardcoded literals (debug, format tokens, single chars, technical)
HARDCODED_ALLOWLIST = re.compile(
    r"^("
    r"[\d.%$#@+\-*/=<>|·•… ]+|"
    r"[A-Za-z]{1,3}|"
    r"TODO|true|false|null|"
    r"\\n|"
    r"application/zip|"
    r"1337"
    r")$"
)

# Patterns that indicate user-facing hardcoded copy
KOTLIN_PATTERNS = [
    re.compile(r'Text\s*\(\s*"([^"]{4,})"'),
    re.compile(r'text\s*=\s*"([^"]{4,})"'),
    re.compile(r'setText\s*\(\s*"([^"]{4,})"'),
    re.compile(r'showLongToast\s*\([^,]+,\s*"([^"]{4,})"'),
    re.compile(r'title\s*=\s*"([^"]{4,})"'),
    re.compile(r'message\s*=\s*"([^"]{4,})"'),
    re.compile(r'note\s*=\s*"([^"]{4,})"'),
]

XML_TEXT_PATTERN = re.compile(r'android:text="(?!@string/)([^"]{3,})"')
XML_HINT_PATTERN = re.compile(r'android:hint="(?!@string/)([^"]{3,})"')

PREVIEW_FUN_PATTERN = re.compile(
    r"@Preview[^\n]*\n(?:@[^\n]+\n)*private fun \w+\(",
    re.MULTILINE,
)


def strip_kotlin_previews(text: str) -> str:
    """Remove @Preview composables so placeholder copy is not flagged."""
    parts: list[str] = []
    last = 0
    for match in PREVIEW_FUN_PATTERN.finditer(text):
        parts.append(text[last : match.start()])
        brace = text.find("{", match.end())
        if brace == -1:
            last = match.end()
            continue
        depth = 0
        end = brace
        for i in range(brace, len(text)):
            if text[i] == "{":
                depth += 1
            elif text[i] == "}":
                depth -= 1
                if depth == 0:
                    end = i + 1
                    break
        last = end
    parts.append(text[last:])
    return "".join(parts)


def load_app_keys(locale: str) -> dict[str, str]:
    path = LOCALES_DIR / f"{locale}.json"
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    app = data.get("app", {})
    return app if isinstance(app, dict) else {}


def check_locale_parity(strict: bool = False) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []
    en_keys = set(load_app_keys(SOURCE_LOCALE).keys())
    if not en_keys:
        errors.append(f"Missing or empty app section in {SOURCE_LOCALE}.json")
        return errors, warnings

    for locale in SUPPORTED_LOCALES:
        if locale == SOURCE_LOCALE:
            continue
        loc_keys = set(load_app_keys(locale).keys())
        missing = en_keys - loc_keys
        if missing:
            msg = (
                f"{locale}.json app section missing {len(missing)} keys "
                f"(fallback to en at build time; run bootstrap --fill-missing)"
            )
            if strict:
                errors.append(msg)
            else:
                warnings.append(msg)
    return errors, warnings


def check_generated_strings() -> list[str]:
    result = subprocess.run(
        [sys.executable, str(SCRIPT_DIR / "generate_strings_from_locales.py"), "--check"],
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        return [result.stderr.strip() or "strings.xml out of sync with locale JSON"]
    return []


def scan_hardcoded() -> list[str]:
    findings: list[str] = []

    for kt_file in KOTLIN_DIR.rglob("*.kt"):
        if "test" in kt_file.parts:
            continue
        text = kt_file.read_text(encoding="utf-8", errors="replace")
        scan_text = strip_kotlin_previews(text)
        for pattern in KOTLIN_PATTERNS:
            for match in pattern.finditer(scan_text):
                literal = match.group(1)
                if HARDCODED_ALLOWLIST.match(literal.strip()):
                    continue
                if literal.startswith("R.string.") or literal.startswith("$"):
                    continue
                # Skip stringResource(...) paths
                if "stringResource" in scan_text[max(0, match.start() - 30) : match.start()]:
                    continue
                rel = kt_file.relative_to(REPO_ROOT)
                findings.append(f"{rel}: hardcoded \"{literal[:60]}\"")

    for xml_file in RES_DIR.rglob("*.xml"):
        if "strings.xml" in xml_file.name or "values-" in str(xml_file):
            if xml_file.name == "strings.xml":
                continue
        content = xml_file.read_text(encoding="utf-8", errors="replace")
        if 'tools:ignore="HardcodedText"' in content:
            continue
        for pattern in (XML_TEXT_PATTERN, XML_HINT_PATTERN):
            for match in pattern.finditer(content):
                literal = match.group(1)
                if literal.startswith("@") or HARDCODED_ALLOWLIST.match(literal.strip()):
                    continue
                rel = xml_file.relative_to(REPO_ROOT)
                findings.append(f"{rel}: hardcoded android:text=\"{literal[:60]}\"")
    return findings


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Android i18n")
    parser.add_argument(
        "--strict-parity",
        action="store_true",
        help="Fail when non-en locale JSON is missing app keys",
    )
    parser.add_argument(
        "--strict-hardcoded",
        action="store_true",
        help="Fail on any hardcoded user-facing string findings",
    )
    parser.add_argument(
        "--skip-hardcoded",
        action="store_true",
        help="Skip hardcoded string scan (locale parity only)",
    )
    args = parser.parse_args()

    errors: list[str] = []
    warnings: list[str] = []
    parity_errors, parity_warnings = check_locale_parity(strict=args.strict_parity)
    errors.extend(parity_errors)
    warnings.extend(parity_warnings)
    errors.extend(check_generated_strings())

    hardcoded: list[str] = []
    if not args.skip_hardcoded:
        hardcoded = scan_hardcoded()
        if args.strict_hardcoded:
            errors.extend(hardcoded)

    if errors:
        print("i18n verification FAILED:", file=sys.stderr)
        for e in errors:
            print(f"  ✗ {e}", file=sys.stderr)
        return 1

    print("i18n verification passed.")
    print(f"  • {len(load_app_keys(SOURCE_LOCALE))} app keys in {SOURCE_LOCALE}.json")
    print(f"  • {len(SUPPORTED_LOCALES)} locales checked")
    print("  • strings.xml in sync with locale JSON")

    for w in warnings:
        print(f"  ⚠ {w}")

    if hardcoded and not args.strict_hardcoded:
        print(f"\n  ⚠ {len(hardcoded)} potential hardcoded strings (warning only):")
        for h in hardcoded[:15]:
            print(f"    - {h}")
        if len(hardcoded) > 15:
            print(f"    … and {len(hardcoded) - 15} more")
        print("  Re-run with --strict-hardcoded to fail the build on these.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
