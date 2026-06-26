#!/usr/bin/env python3
"""Export ASO frame copy (captions + in-app UI strings) for HTML renderer."""

from __future__ import annotations

import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
sys.path.insert(0, str(ROOT / "scripts"))

from aso_metadata import load_master  # noqa: E402
from localization_config import SUPPORTED_LOCALES  # noqa: E402

MASTER_CSV = ROOT / "data/translations/master.csv"
WEBSITE_LOCALES = REPO / "website/secretsnap/locales"
OUT = REPO / "website/secretsnap/aso/data/frames.json"

# master.csv column index per locale (matches import_translations)
LOCALE_COL = {
    "en": 1,
    "zh-Hans": 2,
    "zh-Hant": 3,
    "ja": 4,
    "ko": 5,
    "de": 6,
    "fr": 7,
    "es": 8,
    "pt": 9,
    "it": 10,
    "ru": 11,
    "vi": 12,
    "th": 13,
}

UI_KEYS = [
    "onboardingSlide1Title",
    "onboardingSlide1Subtitle",
    "onboardingSlide1Bullet1",
    "onboardingSlide1Bullet2",
    "onboardingSlide1Bullet3",
    "onboardingSlide2Title",
    "onboardingSlide2Bullet1",
    "onboardingSlide2Bullet2",
    "onboardingSlide2Bullet3",
    "onboardingSlide3Title",
    "onboardingSlide3Subtitle",
    "onboardingSlide3Bullet1",
    "onboardingSlide3Bullet3",
    "intrusionAlert",
    "decoyPasswordTitle",
    "decoyPasswordSummary",
    "paywallTitle",
    "paywallSubtitle",
    "paywallTry7DaysFree",
    "paywallAnnual",
    "paywallLifetime",
    "paywallMostPopular",
    "appName",
]


def load_master_strings() -> dict[str, dict[str, str]]:
    rows: dict[str, dict[str, str]] = {loc: {} for loc in LOCALE_COL}
    with MASTER_CSV.open(encoding="utf-8") as f:
        for row in csv.reader(f):
            if not row or row[0] in ("key", "") or row[0] not in UI_KEYS:
                continue
            key = row[0]
            for loc, idx in LOCALE_COL.items():
                if idx < len(row) and row[idx].strip():
                    val = row[idx].strip()
                    if val.startswith("· "):
                        val = val[2:]
                    rows[loc][key] = val
    return rows


def load_website_app(locale: str) -> dict[str, str]:
    path = WEBSITE_LOCALES / f"{locale}.json"
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    return data.get("app") or {}


def main() -> int:
    aso = load_master()
    master = load_master_strings()
    locales = [loc for loc in SUPPORTED_LOCALES if loc in aso.get("locales", {})]

    payload = {
        "meta": {
            "slides": [
                {"id": 1, "screen": "onboarding_1", "asc": "01_private_vault"},
                {"id": 2, "screen": "gallery", "asc": "02_import_organize"},
                {"id": 3, "screen": "intrusion", "asc": "03_intrusion_alerts"},
                {"id": 4, "screen": "decoy", "asc": "04_disguise_mode"},
                {"id": 5, "screen": "paywall", "asc": "05_luban_lock_pro"},
            ],
            "size": {"width": 1290, "height": 2796},
        },
        "locales": {},
    }

    for loc in locales:
        entry = aso["locales"][loc]
        caps = entry.get("screenshot_captions") or []
        ui = {**master.get(loc, {}), **load_website_app(loc)}
        # Normalize website onboarding keys → master-style keys
        mapping = {
            "onboarding_slide1_title": "onboardingSlide1Title",
            "onboarding_slide1_bullet1": "onboardingSlide1Bullet1",
            "onboarding_slide1_bullet2": "onboardingSlide1Bullet2",
            "onboarding_slide1_bullet3": "onboardingSlide1Bullet3",
            "onboarding_slide2_title": "onboardingSlide2Title",
            "onboarding_slide2_bullet1": "onboardingSlide2Bullet1",
            "onboarding_slide2_bullet2": "onboardingSlide2Bullet2",
            "onboarding_slide2_bullet3": "onboardingSlide2Bullet3",
            "onboarding_slide3_title": "onboardingSlide3Title",
            "onboarding_slide3_bullet1": "onboardingSlide3Bullet1",
            "onboarding_slide3_bullet3": "onboardingSlide3Bullet3",
            "decoy_password_title": "decoyPasswordTitle",
            "decoy_password_summary": "decoyPasswordSummary",
        }
        for src, dst in mapping.items():
            if src in ui and dst not in ui:
                ui[dst] = ui[src].lstrip("· ").strip()

        if "appName" not in ui:
            ui["appName"] = entry.get("title", "SecretSnap").split("-")[0].split(":")[0].strip()

        payload["locales"][loc] = {
            "captions": caps[:5],
            "ui": ui,
        }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Wrote {OUT} ({len(locales)} locales)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
