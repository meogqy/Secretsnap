#!/usr/bin/env python3
"""Backfill missing locales in Localizable.xcstrings with the English source.

For every locale listed in `TARGET_LOCALES` that is not yet present in the
String Catalog, this script:

  1. Adds an entry under `strings.<key>.localizations.<locale>` mirroring
     the English source (`sourceString` style, marked `state: "needs-review"`).
  2. Preserves all existing translations untouched.

The result is a *locally-complete* catalog: at runtime, the iOS app shows
the English fallback for any not-yet-translated key (Apple's standard
behavior), and `LocalizationDebugOverlay` highlights the gaps for QA.

Per docs/languages.md, the 41 LTR locales are split into Core, South
Asian, European, and Other groups.

Run from the project root:

    python3 scripts/backfill_xcstrings_locales.py
    python3 scripts/backfill_xcstrings_locales.py --dry-run
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
XCSTRINGS = ROOT / "iOS/SecretSnap/Resources/Localizable.xcstrings"

# All 41 LTR locales from docs/languages.md, in priority order.
ALL_41_LOCALES = (
    # Core (13)
    "en", "zh-Hans", "zh-Hant", "ja", "ko",
    "de", "fr", "es", "pt", "it",
    "ru", "vi", "th",
    # South Asian (10)
    "hi", "bn", "pa", "mr", "ml",
    "ta", "te", "kn", "gu", "or",
    # European (15)
    "pl", "nl", "cs", "hr", "ro",
    "sv", "sk", "sl", "uk", "el",
    "hu", "da", "fi", "nb", "ca",
    # Other (3)
    "tr", "ms", "id",
)


def backfill(dry: bool = False) -> int:
    if not XCSTRINGS.exists():
        print(f"error: {XCSTRINGS} not found", file=sys.stderr)
        return 2

    data = json.loads(XCSTRINGS.read_text(encoding="utf-8"))
    src_lang = data.get("sourceLanguage", "en")
    strings = data.setdefault("strings", {})
    existing = {
        loc for v in strings.values()
        for loc in (v.get("localizations") or {}).keys()
    }
    existing.add(src_lang)

    missing = [loc for loc in ALL_41_LOCALES if loc not in existing]
    print(f"📝 source: {XCSTRINGS.relative_to(ROOT)}")
    print(f"📦 sourceLanguage: {src_lang}")
    print(f"📊 already present: {len(existing)} locale(s)")
    print(f"➕ backfilling:     {len(missing)} locale(s) "
          f"({', '.join(missing) or 'none'})")
    print()

    if not missing:
        print("✅ nothing to do")
        return 0

    new_keys_added = 0
    for key, entry in strings.items():
        locs = entry.setdefault("localizations", {})
        # Use source string as the fallback value for missing locales. We
        # mark the entry "needs-review" so the LocalizationDebugOverlay
        # surfaces it as a known gap (yellow badge, not red error).
        source_text = (
            (entry.get("stringUnit") or {}).get("value")
            or (entry.get("comment") or "")
        )
        for loc in missing:
            if loc in locs:
                continue
            locs[loc] = {
                "stringUnit": {
                    "state": "needs_review",
                    "value": source_text,
                }
            }
            new_keys_added += 1

    if dry:
        print(f"  · would add {new_keys_added} translation units "
              f"({len(missing)} locales × {len(strings)} keys)")
        print()
        print("✅ dry run complete")
        return 0

    # Preserve trailing newline if present (so git diff stays minimal).
    raw = XCSTRINGS.read_text(encoding="utf-8")
    trailing = "\n" if raw.endswith("\n") else ""
    XCSTRINGS.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + trailing,
        encoding="utf-8",
    )
    print(f"  ✔ wrote {new_keys_added} translation units")
    print()
    print("✅ backfill complete")
    print(f"   run `xcodegen` to refresh the .xcodeproj with the new LOCALIZATIONS list")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--dry-run", action="store_true",
                    help="report what would change without writing")
    args = ap.parse_args()
    return backfill(dry=args.dry_run)


if __name__ == "__main__":
    sys.exit(main())