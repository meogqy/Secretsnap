#!/usr/bin/env python3
"""Scan Swift sources for string literals and categorize localization tier.

Usage:
  python3 scripts/audit_string_literals.py [--path SecretSnap]

Output categories:
  TRANSLATABLE  — user-facing literal; migrate to L10n + Localizable.xcstrings
  SYSTEM_NATIVE — near a system API; prefer removing custom labels
  IGNORE        — identifiers, symbols, logs, tests
"""

from __future__ import annotations

import argparse
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

STRING_RE = re.compile(r'"((?:\\.|[^"\\])*)"')
SYSTEM_API_MARKERS = (
    "UIActivityViewController",
    "UIDocumentPickerViewController",
    "UIImagePickerController",
    "fileImporter",
    "PHPicker",
    "LAContext",
)
IGNORE_PATTERNS = (
    re.compile(r"^[a-z][a-z0-9._-]*$"),  # identifiers
    re.compile(r"^[A-Z][a-zA-Z]+$"),  # SF Symbol-ish single word
    re.compile(r"^\d"),  # numbers
    re.compile(r"^%"),  # format tokens
    re.compile(r"accessibilityIdentifier"),
    re.compile(r"NSLog"),
)
SF_SYMBOL_RE = re.compile(r"^[a-z][a-z0-9.+-]+$")
URL_RE = re.compile(r"^(?:https?://|file://|[a-z][a-z0-9+.-]+://)")
PLAYBACK_SPEED_RE = re.compile(r"^\d+(?:\.\d+)?x$")


def classify(line: str, literal: str) -> str:
    stripped = line.strip()
    if stripped.startswith("//") or stripped.startswith("///") or stripped.startswith("*"):
        return "IGNORE"
    if len(literal) < 2:
        return "IGNORE"
    if r"\(" in literal or "\\(" in line:
        return "IGNORE"
    if literal.startswith("group.") or literal.startswith("com."):
        return "IGNORE"
    if literal.startswith(".") and len(literal) < 12:
        return "IGNORE"
    if any(p.search(line) for p in IGNORE_PATTERNS):
        return "IGNORE"
    if URL_RE.match(literal):
        return "IGNORE"
    if PLAYBACK_SPEED_RE.match(literal):
        return "IGNORE"
    if "systemName:" in line and SF_SYMBOL_RE.match(literal):
        return "IGNORE"
    if literal.startswith("/") and literal.count("/") >= 2:
        return "IGNORE"
    if any(marker in line for marker in SYSTEM_API_MARKERS):
        return "SYSTEM_NATIVE"
    # Heuristic: contains spaces or punctuation → likely UI copy
    if " " in literal or "…" in literal or "?" in literal or "." in literal:
        return "TRANSLATABLE"
    if not literal.isascii():
        return "TRANSLATABLE"
    return "IGNORE"


def scan(path: Path) -> list[tuple[str, str, str, int]]:
    findings: list[tuple[str, str, str, int]] = []
    for file in sorted(path.rglob("*.swift")):
        if "DerivedData" in str(file):
            continue
        text = file.read_text(encoding="utf-8", errors="ignore")
        for lineno, line in enumerate(text.splitlines(), 1):
            if "String(localized:" in line or "L10n." in line:
                continue
            for m in STRING_RE.finditer(line):
                lit = m.group(1)
                if not lit or lit.startswith("\\"):
                    continue
                tier = classify(line, lit)
                if tier != "IGNORE":
                    findings.append((tier, str(file.relative_to(ROOT)), lit, lineno))
    return findings


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--path", default="SecretSnap", help="Relative path under IOS/")
    args = parser.parse_args()
    target = ROOT / args.path
    findings = scan(target)

    by_tier: dict[str, list] = {"TRANSLATABLE": [], "SYSTEM_NATIVE": []}
    for item in findings:
        by_tier[item[0]].append(item)

    print(f"# Localization audit — {target.name}\n")
    for tier in ("TRANSLATABLE", "SYSTEM_NATIVE"):
        print(f"## {tier} ({len(by_tier[tier])})\n")
        for _, rel, lit, lineno in by_tier[tier][:80]:
            preview = lit if len(lit) <= 72 else lit[:69] + "..."
            print(f"  [{tier}] {rel}:{lineno}  \"{preview}\"")
        if len(by_tier[tier]) > 80:
            print(f"  ... and {len(by_tier[tier]) - 80} more")
        print()


if __name__ == "__main__":
    main()
