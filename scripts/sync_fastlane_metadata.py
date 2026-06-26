#!/usr/bin/env python3
"""Drain iOS/data/aso/store-metadata.yaml into a Fastlane-compliant tree.

Writes::

    fastlane/metadata/<locale>/
        name.txt              # App Name (≤30 chars)
        subtitle.txt          # Subtitle (≤30 chars)
        description.md        # Full description (Markdown)
        keywords.txt          # Keywords (≤100 chars, comma-separated)
        release_notes.txt     # What's New
        promotional_text.txt  # Promotional text (≤170 chars)

The Apple language code is mapped 1:1 to the YAML key, so a single source
of truth (the YAML) drives both the on-device String Catalog and the
App Store Connect copy. Run after any edit to the YAML:

    python3 scripts/sync_fastlane_metadata.py
    python3 scripts/sync_fastlane_metadata.py --dry-run
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Iterable

try:
    import yaml
except ImportError as exc:  # pragma: no cover
    print("error: PyYAML is required (pip install pyyaml)", file=sys.stderr)
    raise SystemExit(1) from exc


# ── Paths ────────────────────────────────────────────────────────────────
ROOT = Path(__file__).resolve().parents[1]
YAML_PATH = ROOT / "iOS" / "data" / "aso" / "store-metadata.yaml"
FASTLANE_METADATA = ROOT / "fastlane" / "metadata"

# App Store Connect's expected directory keys use Apple's official
# language codes (matching LOCALIZATIONS in iOS/project.yml). All 41
# locales listed in the YAML already match this set, except `en` which
# Fastlane spells as `en-US` (the regional form) per deliver's docs.
APPLE_LOCALES = (
    # Core (13)
    "en", "zh-Hans", "zh-Hant",
    "ja", "ko",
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

# Map YAML key → Fastlane folder name. Add to this dict whenever a locale
# diverges from the Apple code (e.g. base language → region-specific).
FOLDER_OVERRIDES = {
    "en": "en-US",
}

# Field length caps enforced by App Store Connect. We clip rather than
# fail so a stale YAML can never break the build — but we always log the
# clip so ASO review catches it.
LIMITS = {
    "name": 30,
    "subtitle": 30,
    "keywords": 100,
    "promotional_text": 170,
    "description": 4000,
}


def clip(text: str, limit: int) -> str:
    """Trim trailing whitespace and clip to `limit` chars with an ellipsis."""
    text = text.rstrip()
    if len(text) <= limit:
        return text
    return text[: limit - 1].rstrip() + "…"


def write(path: Path, body: str, *, limit: int | None = None, dry: bool = False) -> int:
    """Write `body` to `path` (creating parents). Returns clipped length."""
    if limit is not None:
        original = body
        body = clip(body, limit)
        if body != clip(original.rstrip(), limit):
            print(f"  ⚠ clipped to {limit} chars: {path.relative_to(ROOT)}",
                  file=sys.stderr)
    if dry:
        print(f"  · {path.relative_to(ROOT)}  ({len(body)} chars)")
        return len(body)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(body, encoding="utf-8")
    print(f"  ✔ {path.relative_to(ROOT)}  ({len(body)} chars)")
    return len(body)


def iter_locales(data: dict) -> Iterable[tuple[str, dict]]:
    locales = data.get("locales") or {}
    for code in APPLE_LOCALES:
        if code in locales:
            yield code, locales[code]
        else:
            print(f"  ⚠ missing YAML locale: {code}", file=sys.stderr)


def sync(dry: bool = False) -> int:
    if not YAML_PATH.exists():
        print(f"error: {YAML_PATH} not found", file=sys.stderr)
        return 2

    data = yaml.safe_load(YAML_PATH.read_text(encoding="utf-8"))
    print(f"📝 source: {YAML_PATH.relative_to(ROOT)}")
    print(f"📂 target: {FASTLANE_METADATA.relative_to(ROOT)}/")
    print()

    total = 0
    for code, body in iter_locales(data):
        folder = FOLDER_OVERRIDES.get(code, code)
        out_dir = FASTLANE_METADATA / folder
        if folder != code:
            print(f"— {code} → {folder} ({body.get('display_name', code)})")
        else:
            print(f"— {code} ({body.get('display_name', code)})")

        write(out_dir / "name.txt",
              body.get("title") or "SecretSnap",
              limit=LIMITS["name"], dry=dry)
        write(out_dir / "subtitle.txt",
              body.get("subtitle") or "",
              limit=LIMITS["subtitle"], dry=dry)
        write(out_dir / "description.md",
              body.get("description") or "",
              limit=LIMITS["description"], dry=dry)
        write(out_dir / "keywords.txt",
              body.get("keywords") or "",
              limit=LIMITS["keywords"], dry=dry)
        write(out_dir / "promotional_text.txt",
              body.get("promotional_text") or "",
              limit=LIMITS["promotional_text"], dry=dry)
        write(out_dir / "release_notes.txt",
              body.get("whats_new") or "",
              dry=dry)
        total += 1
        print()

    print(f"✅ synced {total} locale(s)" +
          (" (dry run)" if dry else ""))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--dry-run", action="store_true",
                    help="print planned writes without touching disk")
    args = ap.parse_args()
    return sync(dry=args.dry_run)


if __name__ == "__main__":
    sys.exit(main())