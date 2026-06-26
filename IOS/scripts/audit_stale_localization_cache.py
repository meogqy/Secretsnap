#!/usr/bin/env python3
"""Detect Swift patterns that cache localized strings at static init time.

Cached `static let` / stored-property copies of L10n or String(localized:) resolve
once per process and break non-English UI (see ResetVaultSheet mixed-language bug).

Usage:
  python3 scripts/audit_stale_localization_cache.py
  python3 scripts/audit_stale_localization_cache.py --strict
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SWIFT_ROOT = ROOT / "SecretSnap"

PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    (
        "static let + String(localized:)",
        re.compile(r"static\s+let\s+\w+\s*=\s*String\(localized:"),
    ),
    (
        "static let array/dict containing L10n",
        re.compile(r"static\s+let\s+\w+.*=.*\[.*L10n\."),
    ),
    (
        "stored property initialized with L10n",
        re.compile(r"(?:private|fileprivate|internal|public)?\s*let\s+\w+.*=\s*L10n\."),
    ),
]


def scan(*, strict: bool) -> list[tuple[str, Path, int, str]]:
    findings: list[tuple[str, Path, int, str]] = []
    for file in sorted(SWIFT_ROOT.rglob("*.swift")):
        if "DerivedData" in str(file):
            continue
        lines = file.read_text(encoding="utf-8", errors="ignore").splitlines()
        for i, line in enumerate(lines, start=1):
            stripped = line.strip()
            if stripped.startswith("//"):
                continue
            for label, pat in PATTERNS:
                if pat.search(line):
                    # L10n.swift should use static var after migration
                    if file.name == "L10n.swift" and "static var" in line:
                        continue
                    findings.append((label, file.relative_to(ROOT), i, stripped))
    if not strict:
        # stored-property hits are often local `let` inside functions — filter those
        filtered = []
        for label, path, line_no, text in findings:
            if label == "stored property initialized with L10n" and "func " not in text:
                if re.search(r"^\s*let\s+", text):
                    continue
            filtered.append((label, path, line_no, text))
        findings = filtered
    return findings


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--strict", action="store_true")
    args = parser.parse_args()

    findings = scan(strict=args.strict)
    print(f"Scanned {SWIFT_ROOT}")
    if not findings:
        print("OK — no stale localization cache patterns found.")
        return 0

    print(f"Found {len(findings)} issue(s):\n")
    for label, path, line_no, text in findings:
        print(f"  [{label}] {path}:{line_no}")
        print(f"    {text}")
    print("\nFix: use `static var` computed properties or resolve L10n in View.body.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
