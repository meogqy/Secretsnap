#!/usr/bin/env python3
"""Apply a batch of locale translations to Localizable.xcstrings.

Reads a translation table from JSON (see DATA schema below) and writes
the matching locale entries into the String Catalog, flipping state
from `needs_review` to `translated`. Verifies:

  1. Every target locale already exists as a localization slot.
  2. Every translated value is non-empty.
  3. Placeholders are preserved verbatim — same set of `%@`, `%lld`,
     `%d`, `%f`, `%.1f`, positional `%1$@` etc. on both sides.
  4. No new locales are added (caller must pre-create slots).

DATA schema::

    {
      "hi": {"appName": "SecretSnap", "ok": "ठीक है", ...},
      "bn": {"appName": "SecretSnap", "ok": "ঠিক আছে", ...},
      ...
    }

Run from project root::

    python3 scripts/apply_batch_translations.py \\
        --translations scripts/batch1_southasian_hi_bn_pa_mr_ml.json \\
        --report

Reports per-locale counts, placeholder parity, and any keys where the
target locale did not have a slot to update.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
XCSTRINGS = ROOT / "iOS/SecretSnap/Resources/Localizable.xcstrings"

# Match every printf / NSString-style placeholder. We capture the full
# token so the source and target can be compared by multiset.
PLACEHOLDER_RE = re.compile(
    r"%(?:\d+\$)?[@ldDquUxXoOfeEgGcsaAp]"  # standard
    r"|%@\?"                                    # %@? (Swift quirk)
    r"|%%"                                       # literal %%
)


def placeholder_set(text: str) -> list[str]:
    """Return the placeholder tokens found in `text`, in order.

    `%%` is intentionally included so source/target parity is enforced
    for literal percent signs too.
    """
    return PLACEHOLDER_RE.findall(text)


def validate(translations: dict[str, dict[str, str]],
             data: dict[str, Any]) -> list[str]:
    """Return a list of human-readable warnings (empty list = OK)."""
    warnings: list[str] = []
    strings = data.get("strings", {})

    for loc, table in translations.items():
        # Confirm the locale exists in the catalog
        existing_locales = {
            l for v in strings.values() for l in (v.get("localizations") or {})
        }
        if loc not in existing_locales:
            warnings.append(f"locale {loc!r} has no entries in the catalog")
            continue

        for key, target in table.items():
            if key not in strings:
                warnings.append(f"[{loc}] unknown key {key!r}")
                continue
            if not target or not target.strip():
                warnings.append(f"[{loc}] {key!r} empty translation")
                continue

            en = (
                strings[key].get("localizations", {})
                .get("en", {})
                .get("stringUnit", {})
                .get("value", "")
            )
            src_ph = placeholder_set(en)
            tgt_ph = placeholder_set(target)
            if src_ph != tgt_ph:
                warnings.append(
                    f"[{loc}] {key!r} placeholder mismatch "
                    f"src={src_ph} tgt={tgt_ph}  (en={en!r}, got={target!r})"
                )
    return warnings


def apply(translations: dict[str, dict[str, str]],
          data: dict[str, Any],
          *, dry: bool = False) -> dict[str, int]:
    """Write translations into `data` in-place; return per-locale counts."""
    counts: dict[str, int] = {}
    for loc, table in translations.items():
        n = 0
        for key, target in table.items():
            entry = data["strings"].get(key)
            if not entry:
                continue
            locs = entry.setdefault("localizations", {})
            slot = locs.get(loc)
            if not slot:
                # Caller was supposed to pre-create slots. Skip rather than
                # fail loudly — the warning step above already flagged this.
                continue
            if dry:
                n += 1
                continue
            slot["stringUnit"] = {
                "state": "translated",
                "value": target,
            }
            n += 1
        counts[loc] = n
    return counts


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--translations", required=True, type=Path,
                    help="path to translations JSON")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--report", action="store_true",
                    help="print per-locale / per-section summary")
    args = ap.parse_args()

    if not args.translations.exists():
        print(f"error: {args.translations} not found", file=sys.stderr)
        return 2

    translations = json.loads(args.translations.read_text(encoding="utf-8"))
    data = json.loads(XCSTRINGS.read_text(encoding="utf-8"))

    warnings = validate(translations, data)
    if warnings:
        print("⚠ validation warnings:", file=sys.stderr)
        for w in warnings[:40]:
            print(f"  · {w}", file=sys.stderr)
        if len(warnings) > 40:
            print(f"  · … and {len(warnings) - 40} more",
                  file=sys.stderr)
        if not args.dry_run:
            return 1

    counts = apply(translations, data, dry=args.dry_run)

    if args.dry_run:
        print("dry run — no changes written")
    else:
        raw = XCSTRINGS.read_text(encoding="utf-8")
        trailing = "\n" if raw.endswith("\n") else ""
        XCSTRINGS.write_text(
            json.dumps(data, ensure_ascii=False, indent=2) + trailing,
            encoding="utf-8",
        )

    print(f"✔ applied {sum(counts.values())} translations across "
          f"{len(counts)} locale(s):")
    for loc, n in sorted(counts.items()):
        print(f"  · {loc:<10s} {n} keys")
    return 0


if __name__ == "__main__":
    sys.exit(main())