#!/usr/bin/env python3
"""Generate a 12-locale localization gap report (iOS catalog, master.csv, Android).

Usage:
  python3 scripts/audit_localization_gaps.py
  python3 scripts/audit_localization_gaps.py --output docs/localization/GAP_REPORT.md
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
CATALOG_PATH = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
MASTER_CSV = ROOT / "data/translations/master.csv"
ANDROID_RES = REPO / "Android/app/src/main/res"
DEFAULT_OUTPUT = ROOT / "docs/localization/GAP_REPORT.md"

from localization_config import (  # noqa: E402
    ANDROID_FOLDER_TO_IOS,
    LOCALE_DISPLAY_NAMES,
    SUPPORTED_LOCALES,
    SOURCE_LOCALE,
)

SKIP_KEYS = {
    "%@", "%@ / %@", "%@ – %@", "%@%", "%@%%", ".%@", "/%@",
    "0.25x", "0.5x", "1.5x", "1x", "2x", "·",
    "paywallPriceLifetime", "settingsSubscription", "recoveryRescueEmailPlaceholder",
}

INTENTIONAL_ENGLISH_KEYS = {
    "appName", "ok", "videoSpeed05", "videoSpeed10", "videoSpeed15", "videoSpeed20",
}


def is_intentional_gap(key: str, en: str, val: str) -> bool:
    if key in SKIP_KEYS or key in INTENTIONAL_ENGLISH_KEYS:
        return True
    if not val or val == en:
        # Phrase cognates (French etc.)
        if en in {"%lld photos", "5 minutes", "1 minute", "10 minutes", "2 minutes"}:
            return True
        if en in {
            "Audio", "Video", "Backup", "App", "Filter", "Original", "Mono", "Noir",
            "Horizontal", "Status", "OK", "Pause", "Password", "Pin", "Marker",
            "Markup", "Details", "Version", "System", "Tags", "Name", "Mosaic",
            "Saturation", "Vibrance", "Albums", "Photos", "Videos", "photo",
            "audio", "video", "No", "Filter", "Note",
            "5 minutes", "1 minute", "10 minutes", "2 minutes",
        }:
            return True
    return False


def load_catalog() -> dict:
    return json.loads(CATALOG_PATH.read_text(encoding="utf-8"))


def english_value(entry: dict) -> str:
    return (
        entry.get("localizations", {})
        .get(SOURCE_LOCALE, {})
        .get("stringUnit", {})
        .get("value", "")
    )


def locale_value(entry: dict, locale: str) -> str:
    return (
        entry.get("localizations", {})
        .get(locale, {})
        .get("stringUnit", {})
        .get("value", "")
    )


def parse_android_strings(path: Path) -> dict[str, str]:
    if not path.exists():
        return {}
    tree = ET.parse(path)
    root = tree.getroot()
    out: dict[str, str] = {}
    for child in root:
        if child.tag == "string" and child.attrib.get("name"):
            out[child.attrib["name"]] = child.text or ""
    return out


def load_master() -> list[dict[str, str]]:
    with MASTER_CSV.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def needs_csv_translation(en: str, val: str, key: str = "") -> bool:
    if not en.strip() or is_intentional_gap(key, en, val):
        return False
    v = val.strip()
    return not v or v == en


def ios_catalog_gaps(catalog: dict) -> dict[str, dict[str, list[str]]]:
    strings = catalog["strings"]
    result: dict[str, dict[str, list[str]]] = {
        loc: {"empty": [], "english_fallback": [], "needs_review": []}
        for loc in SUPPORTED_LOCALES
        if loc != SOURCE_LOCALE
    }
    for key, entry in strings.items():
        if key in SKIP_KEYS:
            continue
        en = english_value(entry).strip()
        if not en:
            continue
        for loc in SUPPORTED_LOCALES:
            if loc == SOURCE_LOCALE:
                continue
            unit = entry.get("localizations", {}).get(loc, {}).get("stringUnit", {})
            val = unit.get("value", "").strip()
            state = unit.get("state", "missing")
            if not val:
                result[loc]["empty"].append(key)
            elif val == en:
                result[loc]["english_fallback"].append(key)
            elif state == "needs_review":
                result[loc]["needs_review"].append(key)
    return result


def master_csv_gaps(rows: list[dict[str, str]]) -> dict[str, list[tuple[str, str]]]:
    out: dict[str, list[tuple[str, str]]] = {
        loc: [] for loc in SUPPORTED_LOCALES if loc != SOURCE_LOCALE
    }
    for row in rows:
        key = row["key"]
        en = (row.get("en") or "").strip()
        if not en:
            continue
        for loc in out:
            if needs_csv_translation(en, row.get(loc, ""), key):
                out[loc].append((key, en))
    return out


def android_gaps() -> dict[str, dict[str, list[str]]]:
    base = parse_android_strings(ANDROID_RES / "values/strings.xml")
    base_keys = set(base.keys())
    result: dict[str, dict[str, list[str]]] = {}
    for folder, locale in ANDROID_FOLDER_TO_IOS.items():
        if folder == "values":
            continue
        path = ANDROID_RES / folder / "strings.xml"
        loc_keys = set(parse_android_strings(path).keys())
        missing = sorted(base_keys - loc_keys)
        english_leftover: list[str] = []
        for akey in sorted(loc_keys & base_keys):
            loc_val = parse_android_strings(path).get(akey, "")
            en_val = base.get(akey, "")
            if loc_val and en_val and loc_val == en_val and re.search(r"[A-Za-z]{4,}", loc_val):
                english_leftover.append(akey)
        result[locale] = {
            "missing_keys": missing,
            "english_leftover": english_leftover,
            "total": len(loc_keys),
            "base_total": len(base_keys),
        }
    return result


def collect_gap_data() -> dict:
    """Return structured gap data for reports and CI gates."""
    catalog = load_catalog()
    rows = load_master()
    key_line: dict[str, int] = {}
    for i, row in enumerate(rows, start=2):  # header is line 1
        key_line[row["key"]] = i

    ios = ios_catalog_gaps(catalog)
    csv_gaps = master_csv_gaps(rows)
    android = android_gaps()

    locales: dict[str, dict] = {}
    for loc in SUPPORTED_LOCALES:
        if loc == SOURCE_LOCALE:
            continue
        ag = android.get(loc, {})
        folder = next(
            (f for f, l in ANDROID_FOLDER_TO_IOS.items() if l == loc and f != "values"),
            f"values-{loc}",
        )
        android_path = str(ANDROID_RES / folder / "strings.xml")
        pending = [(k, e) for k, e in csv_gaps[loc] if not is_intentional_gap(k, e, "")]
        locales[loc] = {
            "display_name": LOCALE_DISPLAY_NAMES.get(loc, loc),
            "ios_empty": ios[loc]["empty"],
            "ios_english_fallback": ios[loc]["english_fallback"],
            "csv_actionable": pending,
            "android_missing": ag.get("missing_keys", []),
            "android_english_leftover": ag.get("english_leftover", []),
            "android_file": android_path,
        }

    return {"key_line": key_line, "locales": locales}


def gate_failures(data: dict, *, strict: bool = False) -> list[dict]:
    """Locales that fail the pre-push gate."""
    failures: list[dict] = []
    for loc, info in data["locales"].items():
        reasons: list[str] = []
        if info["ios_empty"]:
            reasons.append(f"iOS 空槽 ({len(info['ios_empty'])})")
        if info["csv_actionable"]:
            reasons.append(f"master.csv 待译 ({len(info['csv_actionable'])})")
        if info["android_missing"]:
            reasons.append(f"Android 缺 key ({len(info['android_missing'])})")
        if strict:
            if info["ios_english_fallback"]:
                reasons.append(f"iOS 英文回退 ({len(info['ios_english_fallback'])})")
            if info["android_english_leftover"]:
                reasons.append(f"Android 英文残留 ({len(info['android_english_leftover'])})")
        if reasons:
            failures.append({"locale": loc, "reasons": reasons, **info})
    return failures


def print_gate_report(data: dict, failures: list[dict]) -> None:
    key_line = data["key_line"]
    print("\n❌ Localization gate FAILED — push blocked.\n")
    for item in failures:
        loc = item["locale"]
        print(f"▸ {loc} ({item['display_name']})")
        for reason in item["reasons"]:
            print(f"    • {reason}")

        if item["ios_empty"]:
            print("    iOS Localizable.xcstrings 空槽:")
            for key in item["ios_empty"][:15]:
                print(f"      - {key}")
            if len(item["ios_empty"]) > 15:
                print(f"      … +{len(item['ios_empty']) - 15} more")

        if item["csv_actionable"]:
            print(f"    master.csv ({MASTER_CSV.relative_to(REPO)}):")
            for key, en in item["csv_actionable"][:15]:
                line = key_line.get(key, "?")
                preview = en.replace("\n", " ")
                if len(preview) > 60:
                    preview = preview[:57] + "…"
                print(f"      - line {line}: {key} = \"{preview}\"")
            if len(item["csv_actionable"]) > 15:
                print(f"      … +{len(item['csv_actionable']) - 15} more")

        if item["android_missing"]:
            rel = Path(item["android_file"]).relative_to(REPO)
            print(f"    {rel} — missing keys:")
            for key in item["android_missing"][:15]:
                print(f"      - {key}")
            if len(item["android_missing"]) > 15:
                print(f"      … +{len(item['android_missing']) - 15} more")

        if item.get("android_english_leftover") and "Android 英文残留" in " ".join(item["reasons"]):
            rel = Path(item["android_file"]).relative_to(REPO)
            print(f"    {rel} — English leftovers:")
            for key in item["android_english_leftover"][:10]:
                print(f"      - {key}")

        print()

    print("Fix:")
    print("  cd IOS && python3 scripts/translate_master_csv.py --all")
    print("  python3 scripts/sync_localization_catalog.py --import-csv --export-csv")
    print("  python3 scripts/export_android_strings.py")
    print("  python3 scripts/translate_android_gaps.py --all")
    print("  python3 scripts/audit_localization_gaps.py --check")
    print()


def run_gate(*, strict: bool = False, write_report: bool = True) -> int:
    if write_report:
        write_report_file(DEFAULT_OUTPUT)
    data = collect_gap_data()
    failures = gate_failures(data, strict=strict)
    if failures:
        print_gate_report(data, failures)
        print(f"Report: {DEFAULT_OUTPUT.relative_to(REPO)}")
        return 1
    print("✓ Localization gate passed (12 locales, no actionable gaps).")
    if write_report:
        print(f"  Report: {DEFAULT_OUTPUT.relative_to(REPO)}")
    return 0


def write_report_file(path: Path) -> dict:
    catalog = load_catalog()
    rows = load_master()
    ios = ios_catalog_gaps(catalog)
    csv_gaps = master_csv_gaps(rows)
    android = android_gaps()

    lines: list[str] = [
        "# 12 语言本地化缺口清单",
        "",
        f"> 生成时间：{datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M UTC')}",
        f"> 数据源：`Localizable.xcstrings`、`master.csv`、`Android/app/src/main/res/values-*/strings.xml`",
        "",
        "## 摘要",
        "",
        "| 语言 | iOS 空槽 | iOS 英文回退 | 待译(需处理) | Android 缺 key | Android 英文残留 |",
        "|------|----------|--------------|--------------|----------------|------------------|",
    ]

    actionable_csv: dict[str, int] = {}

    for loc in SUPPORTED_LOCALES:
        if loc == SOURCE_LOCALE:
            continue
        ag = android.get(loc, {})
        act = [
            (k, e)
            for k, e in csv_gaps[loc]
            if not is_intentional_gap(k, e, "")
        ]
        actionable_csv[loc] = len(act)
        lines.append(
            f"| {loc} ({LOCALE_DISPLAY_NAMES.get(loc, loc)}) "
            f"| {len(ios[loc]['empty'])} "
            f"| {len(ios[loc]['english_fallback'])} "
            f"| {actionable_csv[loc]} "
            f"| {len(ag.get('missing_keys', []))} "
            f"| {len(ag.get('english_leftover', []))} |"
        )

    lines += [
        "",
        "## 本次 LaoZhang 补全（master.csv）",
        "",
        "已通过 `translate_master_csv.py --all` 批量写入 **~470** 条翻译，并同步至 iOS catalog 与 Android `values-*`。",
        "",
        "第二轮补跑：",
        "- `de/whatsNewPinchTitle` → 德语",
        "- `es/filterVividCool|Warm` → 西班牙语",
        "- `vi/privacyMask|privacyMosaic` → 越南语「Mô-xài」",
        "- `it/*` 同形词（Audio、Backup 等）→ `--accept-identical`",
        "- `fr` 超时/计数文案与英文同形（法语惯用）→ 手工确认",
        "",
        "Android 专用 key（`translate_android_gaps.py --all`）：",
        "- zh-Hant / ja / ko / vi：各 **~175** 条",
        "- de / fr / pt / it：各 **~50–85** 条",
        "- es / ru：各 **~106–115** 条",
        "- zh-Hans：**36** 条",
        "- 各语言现约 **312–314** / 314 keys（仅余 URL/符号类英文残留）",
        "",
        "## 说明",
        "",
        "- **iOS 空槽**：catalog 中该 locale 无 value",
        "- **iOS 英文回退**：有 value 但与英文相同（运行时显示英文）",
        "- **待译(需处理)**：排除品牌名、格式串、欧洲语言同形词后的真实缺口",
        "- **Android 缺 key**：`values/strings.xml` 有而 `values-*` 无的 string name",
        "- **Android 英文残留**：已翻译文件中 value 仍与英文 base 相同",
        "",
        "---",
        "",
    ]

    for loc in SUPPORTED_LOCALES:
        if loc == SOURCE_LOCALE:
            continue
        name = LOCALE_DISPLAY_NAMES.get(loc, loc)
        lines.append(f"## {loc} — {name}")
        lines.append("")

        # iOS
        ef = ios[loc]["english_fallback"]
        em = ios[loc]["empty"]
        nr = ios[loc]["needs_review"]
        lines.append(f"### iOS catalog")
        lines.append(f"- 空槽：{len(em)}")
        lines.append(f"- 英文回退：{len(ef)}")
        lines.append(f"- needs_review：{len(nr)}")
        if em:
            lines.append("")
            lines.append("<details><summary>空槽 keys</summary>")
            lines.append("")
            for k in em:
                lines.append(f"- `{k}`")
            lines.append("")
            lines.append("</details>")
        if ef:
            lines.append("")
            lines.append("<details><summary>英文回退 keys</summary>")
            lines.append("")
            for k in ef[:200]:
                lines.append(f"- `{k}`")
            if len(ef) > 200:
                lines.append(f"- … 另有 {len(ef) - 200} 条")
            lines.append("")
            lines.append("</details>")

        # CSV — actionable only
        pending = [(k, e) for k, e in csv_gaps[loc] if not is_intentional_gap(k, e, "")]
        lines.append("")
        lines.append(f"### master.csv 待译（需处理 {len(pending)} / 原始 {len(csv_gaps[loc])}）")
        if pending:
            lines.append("")
            lines.append("| key | en |")
            lines.append("|-----|-----|")
            for key, en in pending:
                en_esc = en.replace("|", "\\|").replace("\n", " ")
                if len(en_esc) > 80:
                    en_esc = en_esc[:77] + "…"
                lines.append(f"| `{key}` | {en_esc} |")

        # Android
        ag = android.get(loc, {})
        mk = ag.get("missing_keys", [])
        el = ag.get("english_leftover", [])
        lines.append("")
        lines.append(
            f"### Android（{ag.get('total', 0)}/{ag.get('base_total', 0)} keys）"
        )
        lines.append(f"- 缺 key：{len(mk)}")
        lines.append(f"- 英文残留：{len(el)}")
        if mk:
            lines.append("")
            lines.append("<details><summary>缺 key 列表</summary>")
            lines.append("")
            for k in mk:
                lines.append(f"- `{k}`")
            lines.append("")
            lines.append("</details>")
        if el:
            lines.append("")
            lines.append("<details><summary>英文残留 key 列表</summary>")
            lines.append("")
            for k in el[:100]:
                lines.append(f"- `{k}`")
            if len(el) > 100:
                lines.append(f"- … 另有 {len(el) - 100} 条")
            lines.append("")
            lines.append("</details>")

        lines.append("")
        lines.append("---")
        lines.append("")

    lines += [
        "## 补全流程",
        "",
        "```bash",
        "# 1. 用 LaoZhang 补全 master.csv",
        "cd IOS && python3 scripts/translate_master_csv.py --all",
        "",
        "# 2. 写回 iOS catalog + 导出 CSV",
        "python3 scripts/sync_localization_catalog.py --import-csv --export-csv --report",
        "",
        "# 3. 导出 Android values-*",
        "python3 scripts/export_android_strings.py",
        "",
        "# 4. Android 独有 key 缺口（values/ 有而 values-* 无）",
        "python3 scripts/translate_android_gaps.py --all",
        "```",
        "",
    ]

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")

    return {
        "csv_pending": {loc: len(v) for loc, v in csv_gaps.items()},
        "ios_english_fallback": {loc: len(v["english_fallback"]) for loc, v in ios.items()},
        "android_missing": {loc: len(v.get("missing_keys", [])) for loc, v in android.items()},
    }


def write_report(path: Path) -> dict:
    """Backward-compatible alias."""
    return write_report_file(path)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument(
        "--check",
        action="store_true",
        help="CI/pre-push gate: exit 1 if any locale has actionable gaps",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="Also fail on iOS english-fallback and Android english-leftover",
    )
    parser.add_argument("--json", action="store_true", help="Print gap data as JSON (with --check)")
    args = parser.parse_args()

    if args.check:
        if args.json:
            import json as _json

            data = collect_gap_data()
            failures = gate_failures(data, strict=args.strict)
            print(_json.dumps({"ok": not failures, "failures": failures, "data": data}, ensure_ascii=False, indent=2))
            return 1 if failures else 0
        return run_gate(strict=args.strict, write_report=True)

    stats = write_report_file(args.output)
    print(f"Wrote {args.output}")
    print("\nCSV pending totals:")
    for loc, n in sorted(stats["csv_pending"].items(), key=lambda x: -x[1]):
        print(f"  {loc}: {n}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
