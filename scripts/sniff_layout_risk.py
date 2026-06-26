#!/usr/bin/env python3
"""Detect localization strings at risk of UI overflow (length vs English baseline).

Scans master.csv, flags keys where any locale exceeds 1.5× the English length,
and writes a prioritized report for pre-release layout review.

Usage:
  python3 scripts/sniff_layout_risk.py
  python3 scripts/sniff_layout_risk.py --write-report
  python3 scripts/sniff_layout_risk.py --ratio 1.6 --min-en-len 4
"""

from __future__ import annotations

import argparse
import csv
import re
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
IOS_DIR = REPO / "IOS" if (REPO / "IOS").is_dir() else REPO / "iOS"
SCRIPTS_DIR = IOS_DIR / "scripts"
MASTER_CSV = IOS_DIR / "data/translations/master.csv"
REPORT_PATH = IOS_DIR / "docs/localization/UI_OVERFLOW_RISK.md"

sys.path.insert(0, str(SCRIPTS_DIR))
from localization_config import LOCALE_DISPLAY_NAMES, SUPPORTED_LOCALES, SOURCE_LOCALE  # noqa: E402

RATIO_THRESHOLD = 1.5
MIN_EN_LEN = 4  # skip ratio check when English is very short (OK, No, …)

# Highest-priority UI surfaces — short labels, buttons, paywall chips.
CRITICAL_KEY_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("paywall", re.compile(r"paywall", re.I)),
    ("settings", re.compile(r"settings", re.I)),
    ("button/btn", re.compile(r"button|btn", re.I)),
    ("tab/nav", re.compile(r"tab|nav|toolbar", re.I)),
    ("chip/badge/pill", re.compile(r"chip|badge|pill|segment", re.I)),
    ("cta/action", re.compile(r"cta|action|toggle|switch", re.I)),
    ("title/label", re.compile(r"title|label|heading", re.I)),
]

HIGH_RISK_LOCALES = {"de", "ru", "fr", "es", "pt", "it"}


@dataclass
class LocaleOverflow:
    locale: str
    text: str
    en_len: int
    loc_len: int
    ratio: float


@dataclass
class OverflowKey:
    line: int
    key: str
    en: str
    en_len: int
    locales: list[LocaleOverflow] = field(default_factory=list)
    ui_tier: str = "standard"
    ui_tags: list[str] = field(default_factory=list)

    @property
    def max_ratio(self) -> float:
        return max((o.ratio for o in self.locales), default=0.0)

    @property
    def worst_locale(self) -> str:
        if not self.locales:
            return ""
        return max(self.locales, key=lambda o: o.ratio).locale


def visible_length(text: str) -> int:
    """Approximate rendered length (strip whitespace/newlines)."""
    return len(re.sub(r"\s+", " ", text.strip()))


def classify_ui_risk(key: str) -> tuple[str, list[str]]:
    tags = [name for name, pat in CRITICAL_KEY_PATTERNS if pat.search(key)]
    if any(t in {"paywall", "settings", "button/btn"} for t in tags):
        return "critical", tags
    if tags:
        return "elevated", tags
    return "standard", tags


def is_skippable_key(key: str, en: str) -> bool:
    if not en.strip():
        return True
    if key in {"%@", "%@ / %@", "%@ – %@", "%@%", ".%@", "/%@"}:
        return True
    if re.fullmatch(r"[\d.x%+/\s$@]+", en):
        return True
    return False


def load_rows() -> list[dict[str, str]]:
    with MASTER_CSV.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def analyze(rows: list[dict[str, str]], *, ratio_threshold: float, min_en_len: int) -> list[OverflowKey]:
    target_locales = [loc for loc in SUPPORTED_LOCALES if loc != SOURCE_LOCALE]
    findings: list[OverflowKey] = []

    for line_no, row in enumerate(rows, start=2):
        key = row["key"]
        en = (row.get(SOURCE_LOCALE) or "").strip()
        if is_skippable_key(key, en):
            continue

        en_len = visible_length(en)
        if en_len < min_en_len:
            continue

        overflows: list[LocaleOverflow] = []
        for loc in target_locales:
            val = (row.get(loc) or "").strip()
            if not val:
                continue
            loc_len = visible_length(val)
            ratio = loc_len / en_len
            if ratio > ratio_threshold:
                overflows.append(
                    LocaleOverflow(
                        locale=loc,
                        text=val,
                        en_len=en_len,
                        loc_len=loc_len,
                        ratio=ratio,
                    )
                )

        if not overflows:
            continue

        tier, tags = classify_ui_risk(key)
        findings.append(
            OverflowKey(
                line=line_no,
                key=key,
                en=en,
                en_len=en_len,
                locales=sorted(overflows, key=lambda o: -o.ratio),
                ui_tier=tier,
                ui_tags=tags,
            )
        )

    return findings


def summarize_by_locale(findings: list[OverflowKey]) -> dict[str, int]:
    counts: dict[str, int] = defaultdict(int)
    for item in findings:
        for o in item.locales:
            counts[o.locale] += 1
    return dict(counts)


def truncate(text: str, limit: int = 64) -> str:
    one_line = re.sub(r"\s+", " ", text.strip())
    if len(one_line) <= limit:
        return one_line
    return one_line[: limit - 1] + "…"


def write_report(
    findings: list[OverflowKey],
    *,
    ratio_threshold: float,
    min_en_len: int,
) -> None:
    by_locale = summarize_by_locale(findings)
    critical = [f for f in findings if f.ui_tier == "critical"]
    elevated = [f for f in findings if f.ui_tier == "elevated"]
    standard = [f for f in findings if f.ui_tier == "standard"]

    def sort_key(f: OverflowKey) -> tuple:
        return (-int(f.ui_tier == "critical"), -int(f.ui_tier == "elevated"), -f.max_ratio, f.line)

    lines: list[str] = [
        "# UI Overflow Risk Report",
        "",
        f"> Generated: {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M UTC')}",
        f"> Source: `data/translations/master.csv`",
        f"> Rule: locale length > **{ratio_threshold:.1f}×** English (min English length {min_en_len})",
        "",
        "## Summary",
        "",
        f"| Metric | Value |",
        f"|--------|-------|",
        f"| Keys flagged | **{len(findings)}** |",
        f"| **UI 风险警告 (critical)** | **{len(critical)}** |",
        f"| Elevated UI risk | {len(elevated)} |",
        f"| Standard overflow | {len(standard)} |",
        "",
        "### Flags per locale",
        "",
        "| Locale | Overflow keys | Avg max ratio |",
        "|--------|---------------|---------------|",
    ]

    locale_max_ratios: dict[str, list[float]] = defaultdict(list)
    for item in findings:
        for o in item.locales:
            locale_max_ratios[o.locale].append(o.ratio)

    for loc in [l for l in SUPPORTED_LOCALES if l != SOURCE_LOCALE]:
        count = by_locale.get(loc, 0)
        ratios = locale_max_ratios.get(loc, [])
        avg = sum(ratios) / len(ratios) if ratios else 0.0
        name = LOCALE_DISPLAY_NAMES.get(loc, loc)
        marker = " ⚠️" if loc in HIGH_RISK_LOCALES and count > 0 else ""
        lines.append(f"| {loc} ({name}) | {count} | {avg:.2f}×{marker} |")

    lines += [
        "",
        "German (`de`) and Russian (`ru`) typically produce the longest strings in this app.",
        "",
        "---",
        "",
        "## UI 风险警告 — Critical",
        "",
        "Keys matching **paywall**, **settings**, **button/btn** (and similar compact UI surfaces).",
        "Verify on smallest supported iPhone width and Android narrow devices **before release**.",
        "",
    ]

    if critical:
        lines += [
            "| Line | Key | EN (len) | Worst locale | Ratio | UI tags |",
            "|------|-----|----------|--------------|-------|---------|",
        ]
        for item in sorted(critical, key=sort_key):
            worst = item.locales[0]
            tags = ", ".join(item.ui_tags) if item.ui_tags else "—"
            en_preview = truncate(item.en, 40).replace("|", "\\|")
            lines.append(
                f"| {item.line} | `{item.key}` | {en_preview} ({item.en_len}) "
                f"| {worst.locale} ({worst.loc_len}) | **{worst.ratio:.2f}×** | {tags} |"
            )
        lines += ["", "<details><summary>Critical — full strings</summary>", ""]
        for item in sorted(critical, key=sort_key):
            lines.append(f"### `{item.key}` (line {item.line})")
            lines.append(f"- **EN** ({item.en_len}): {truncate(item.en, 120)}")
            for o in item.locales:
                name = LOCALE_DISPLAY_NAMES.get(o.locale, o.locale)
                lines.append(
                    f"- **{o.locale}** ({name}) — {o.ratio:.2f}× ({o.loc_len}): {truncate(o.text, 120)}"
                )
            lines.append("")
        lines += ["</details>", ""]
    else:
        lines.append("_No critical UI keys above threshold._")
        lines.append("")

    lines += ["---", "", "## Elevated UI risk", ""]
    if elevated:
        lines += [
            "| Line | Key | EN (len) | Worst locale | Ratio | UI tags |",
            "|------|-----|----------|--------------|-------|---------|",
        ]
        for item in sorted(elevated, key=sort_key)[:80]:
            worst = item.locales[0]
            tags = ", ".join(item.ui_tags)
            en_preview = truncate(item.en, 40).replace("|", "\\|")
            lines.append(
                f"| {item.line} | `{item.key}` | {en_preview} ({item.en_len}) "
                f"| {worst.locale} ({worst.loc_len}) | {worst.ratio:.2f}× | {tags} |"
            )
        if len(elevated) > 80:
            lines.append(f"\n_… and {len(elevated) - 80} more elevated keys._")
    else:
        lines.append("_None._")
    lines.append("")

    lines += ["---", "", "## All overflow keys (by max ratio)", ""]
    lines += [
        "| Line | Key | EN len | Max ratio | Locales over threshold |",
        "|------|-----|--------|-----------|------------------------|",
    ]
    for item in sorted(findings, key=lambda f: (-f.max_ratio, f.line))[:120]:
        locs = ", ".join(f"{o.locale} {o.ratio:.2f}×" for o in item.locales[:4])
        if len(item.locales) > 4:
            locs += f" +{len(item.locales) - 4}"
        lines.append(
            f"| {item.line} | `{item.key}` | {item.en_len} | {item.max_ratio:.2f}× | {locs} |"
        )
    if len(findings) > 120:
        lines.append(f"\n_… and {len(findings) - 120} more keys. Re-run with `--json` for full export._")

    lines += [
        "",
        "---",
        "",
        "## Pre-release checklist",
        "",
        "1. Simulator: iPhone SE (3rd gen) + iPhone 16 Pro Max, locales **de** and **ru** first.",
        "2. Focus on **Critical** keys in Settings tabs, paywall CTAs, and toolbar buttons.",
        "3. Android: `values-de`, `values-ru` on narrow width (360dp).",
        "4. Re-run after copy edits:",
        "",
        "```bash",
        "python3 scripts/sniff_layout_risk.py --write-report",
        "```",
        "",
    ]

    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Sniff UI overflow risk from master.csv lengths")
    parser.add_argument("--write-report", action="store_true", help=f"Write {REPORT_PATH.name}")
    parser.add_argument("--ratio", type=float, default=RATIO_THRESHOLD, help="Length ratio threshold")
    parser.add_argument("--min-en-len", type=int, default=MIN_EN_LEN, help="Min English length to check")
    parser.add_argument("--json", action="store_true", help="Print findings as JSON")
    args = parser.parse_args()

    if not MASTER_CSV.exists():
        print(f"error: master.csv not found: {MASTER_CSV}", file=sys.stderr)
        return 2

    rows = load_rows()
    findings = analyze(rows, ratio_threshold=args.ratio, min_en_len=args.min_en_len)

    critical = sum(1 for f in findings if f.ui_tier == "critical")
    by_locale = summarize_by_locale(findings)

    print(f"master.csv: {MASTER_CSV}")
    print(f"  ratio threshold:  >{args.ratio:.1f}× English")
    print(f"  keys flagged:     {len(findings)}")
    print(f"  critical UI risk: {critical}")
    print("\nTop locales by overflow count:")
    for loc, n in sorted(by_locale.items(), key=lambda x: -x[1])[:6]:
        print(f"  {loc}: {n}")

    if args.json:
        import json

        payload = [
            {
                "line": f.line,
                "key": f.key,
                "en": f.en,
                "en_len": f.en_len,
                "ui_tier": f.ui_tier,
                "ui_tags": f.ui_tags,
                "max_ratio": round(f.max_ratio, 3),
                "locales": [
                    {
                        "locale": o.locale,
                        "len": o.loc_len,
                        "ratio": round(o.ratio, 3),
                        "text": o.text,
                    }
                    for o in f.locales
                ],
            }
            for f in sorted(findings, key=lambda x: -x.max_ratio)
        ]
        print(json.dumps(payload, ensure_ascii=False, indent=2))

    if args.write_report:
        write_report(findings, ratio_threshold=args.ratio, min_en_len=args.min_en_len)
        print(f"\nWrote {REPORT_PATH}")

    return 1 if critical else 0


if __name__ == "__main__":
    raise SystemExit(main())
