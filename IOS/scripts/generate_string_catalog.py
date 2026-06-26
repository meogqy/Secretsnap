#!/usr/bin/env python3
"""Build or refresh Localizable.xcstrings.

Default: merge zh-Hans from ios_cn into the existing catalog (keeps L10n.swift).

One-time migration (--rewrite-l10n) also regenerates L10n.swift from a legacy
English L10n file. After migration, add new keys in L10n.swift + Xcode catalog.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEGACY_EN_L10N = ROOT.parent / "ios_en_legacy_L10n_backup.swift"  # optional
L10N_SWIFT = ROOT / "SecretSnap/Core/Localization/L10n.swift"
ZH_L10N = ROOT.parent / "ios_cn/SecretSnap/Core/Localization/L10n.swift"
OUT_CATALOG = ROOT / "SecretSnap/Resources/Localizable.xcstrings"

LOCALES_SKELETON = [
    "ja",
    "ko",
    "de",
    "th",
    "vi",
    "fr",
    "es",
    "pt-BR",
    "ru",
]

LET_RE = re.compile(
    r"static let (?P<name>`?continue`?|\w+) = \"(?P<value>(?:\\.|[^\"])*)\""
)
FUNC_RE = re.compile(
    r"static func (?P<name>\w+)\((?P<args>[^)]*)\) -> String \{[^\"]*\"(?P<value>(?:\\.|[^\"])*)\""
)
FUNC_INTERP_RE = re.compile(
    r"static func (?P<name>\w+)\((?P<args>[^)]*)\) -> String \{\s*\"(?P<value>(?:\\.|[^\"])*)\"\s*\}"
)


def unescape(s: str) -> str:
    return s.encode().decode("unicode_escape") if "\\" in s else s


def parse_l10n(path: Path) -> dict[str, str]:
    text = path.read_text(encoding="utf-8")
    entries: dict[str, str] = {}

    for m in LET_RE.finditer(text):
        name = m.group("name").strip("`")
        entries[name] = m.group("value")

    for m in FUNC_RE.finditer(text):
        name = m.group("name")
        if name not in entries:
            entries[name] = m.group("value")

    # Interpolation-only return (template in body)
    for m in re.finditer(
        r'static func (\w+)\([^)]*\) -> String \{\s*"([^"]*)"\s*\}',
        text,
    ):
        name, value = m.group(1), m.group(2)
        if name not in entries and "%" not in value and "\\(" in value:
            # inline swift interpolation — handled separately
            pass

    # String(format style bodies
    for m in re.finditer(
        r'static func (\w+)\([^)]*\) -> String \{\s*"([^"]*(?:\\.[^"]*)*)"\s*\}',
        text,
    ):
        name, value = m.group(1), m.group(2)
        entries.setdefault(name, value)

    return entries


def swift_name_to_key(name: str) -> str:
    return name


def to_format_string(en_value: str, swift_name: str, en_entries: dict[str, str]) -> str:
    """Convert Swift interpolation patterns to String Catalog format tokens."""
    v = en_entries.get(swift_name, en_value)
    # Order matters: longer patterns first
    replacements = [
        (r"\\\(minutes == 1 \? \"\" : \"s\"\)", ""),  # recoveryLockout plural hack
        (r"\\\(minutes\)", "%lld"),
        (r"\\\(count\)", "%lld"),
        (r"\\\(success\)", "%lld"),
        (r"\\\(failure\)", "%lld"),
        (r"\\\(version\)", "%@"),
        (r"\\\(message\)", "%@"),
        (r"\\\(fileName\)", "%@"),
        (r"\\\(hint\)", "%@"),
        (r"\\\(kind\)", "%@"),
        (r"\\\(timestamp\)", "%@"),
        (r"\\\(cannotUndo\)", "%@"),
    ]
    out = v
    for pat, repl in replacements:
        out = re.sub(pat, repl, out)
    # recoveryLockout special case
    if swift_name == "recoveryLockout":
        return "Too many failed attempts. Try again in %lld minute(s)."
    return out


def func_swift_signature(name: str, args: str, format_key: str) -> str:
    arg_list = [a.strip() for a in args.split(",") if a.strip()]
    if not arg_list:
        return f'    static func {name}() -> String {{\n        String(localized: "{format_key}")\n    }}'

    params = ", ".join(arg_list)
    arg_names = [a.split(":")[0].strip().lstrip("_") for a in arg_list]

    if name == "deleteBackupConfirm":
        return (
            f"    static func {name}({params}) -> String {{\n"
            f'        String(format: String(localized: "{format_key}"), fileName, cannotUndo)\n'
            f"    }}"
        )

    if len(arg_names) == 1:
        return (
            f"    static func {name}({params}) -> String {{\n"
            f'        String(format: String(localized: "{format_key}"), {arg_names[0]})\n'
            f"    }}"
        )

    # multiple args — String(format:..., a, b)
    joined = ", ".join(arg_names)
    return (
        f"    static func {name}({params}) -> String {{\n"
        f'        String(format: String(localized: "{format_key}"), {joined})\n'
        f"    }}"
    )


def build_catalog(en: dict[str, str], zh: dict[str, str]) -> dict:
    strings: dict = {}

    for key, en_value in sorted(en.items()):
        format_value = to_format_string(en_value, key, en)
        locs: dict = {
            "en": {
                "stringUnit": {
                    "state": "translated",
                    "value": format_value,
                }
            }
        }
        if key in zh:
            zh_fmt = to_format_string(zh[key], key, zh)
            locs["zh-Hans"] = {
                "stringUnit": {
                    "state": "translated",
                    "value": zh_fmt,
                }
            }
        for locale in LOCALES_SKELETON:
            locs[locale] = {
                "stringUnit": {
                    "state": "new",
                    "value": format_value,
                }
            }

        strings[key] = {"localizations": locs}

    return {
        "sourceLanguage": "en",
        "strings": strings,
        "version": "1.0",
    }


def build_l10n_swift(en_path: Path) -> str:
    text = en_path.read_text(encoding="utf-8")
    lines = ["import Foundation", "", "enum L10n {"]

    current_section = ""
    for raw in text.splitlines():
        stripped = raw.strip()
        if stripped.startswith("// ") and not stripped.startswith("// MARK"):
            section = stripped[3:].strip()
            if section and section != current_section:
                current_section = section
                lines.append("")
                lines.append(f"    // {section}")

        m_let = LET_RE.match(stripped)
        if m_let:
            name = m_let.group("name").strip("`")
            key = swift_name_to_key(name)
            if name == "continue":
                lines.append(f'    static let `continue` = String(localized: "{key}")')
            else:
                lines.append(f'    static let {name} = String(localized: "{key}")')
            continue

        m_func = re.match(r"static func (\w+)\(([^)]*)\) -> String", stripped)
        if m_func:
            name, args = m_func.group(1), m_func.group(2)
            key = swift_name_to_key(name)
            # peek format — use catalog key
            lines.append(func_swift_signature(name, args, key))
            continue

    lines.append("}")
    lines.append("")
    return "\n".join(lines)


def load_en_from_catalog(path: Path) -> dict[str, str]:
    data = json.loads(path.read_text(encoding="utf-8"))
    out: dict[str, str] = {}
    for key, entry in data.get("strings", {}).items():
        en = entry.get("localizations", {}).get("en", {}).get("stringUnit", {}).get("value")
        if en:
            out[key] = en
    return out


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--rewrite-l10n",
        action="store_true",
        help="Regenerate L10n.swift from legacy English file (one-time migration)",
    )
    parser.add_argument(
        "--legacy-en",
        type=Path,
        default=LEGACY_EN_L10N,
        help="Path to legacy English L10n.swift with literal strings",
    )
    args = parser.parse_args()

    if args.rewrite_l10n:
        if not args.legacy_en.exists():
            print(f"Legacy English L10n not found: {args.legacy_en}", file=sys.stderr)
            sys.exit(1)
        en = parse_l10n(args.legacy_en)
        L10N_SWIFT.write_text(build_l10n_swift(args.legacy_en), encoding="utf-8")
        print(f"Wrote {L10N_SWIFT}")
    elif OUT_CATALOG.exists():
        en = load_en_from_catalog(OUT_CATALOG)
    else:
        print("No catalog found. Run once with --rewrite-l10n and --legacy-en.", file=sys.stderr)
        sys.exit(1)

    zh = parse_l10n(ZH_L10N) if ZH_L10N.exists() else {}
    catalog = build_catalog(en, zh)
    OUT_CATALOG.parent.mkdir(parents=True, exist_ok=True)
    OUT_CATALOG.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    print(f"Keys: {len(en)}")
    print(f"zh-Hans filled: {sum(1 for k in en if k in zh)}")
    print(f"Wrote {OUT_CATALOG}")


if __name__ == "__main__":
    main()
