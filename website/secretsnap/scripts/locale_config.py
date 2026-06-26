"""Website locale list — aligned with iOS/languages.yml (41 LTR locales)."""

from __future__ import annotations

import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "scripts"))

from l10n.languages import (  # noqa: E402
    LANG_SWITCHER_LABELS,
    LOCALE_DISPLAY_NAMES,
    SOURCE_LOCALE,
    SUPPORTED_LOCALES,
)

# Sections translated in priority order (legal first for in-app links).
TRANSLATION_SECTIONS: list[str] = [
    "meta",
    "nav",
    "footer",
    "privacy",
    "terms",
    "common",
    "home",
    "features",
    "support",
]
