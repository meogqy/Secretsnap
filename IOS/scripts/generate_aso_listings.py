#!/usr/bin/env python3
"""Generate App Store ASO listing markdown files from store-metadata.yaml."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "launch"

sys.path.insert(0, str(ROOT / "scripts"))
from aso_listing_locales import (  # noqa: E402
    ASC_LOCALE,
    FILE_CODE,
    KEEP_FILES,
    LOCALE_ORDER,
    LOCALE_ZH,
    WEBSITE,
    listing_filename,
)
from aso_metadata import ASO_MASTER, load_master  # noqa: E402
from generate_aso_paste_tool import write_paste_tool  # noqa: E402

EMOJI_HEADER = re.compile(
    r"^[\U0001F300-\U0001FAFF\U00002600-\U000027BF]\s*(.+)$",
    re.MULTILINE,
)


def format_description(text: str) -> str:
    """Normalize YAML description for App Store Connect paste (no emoji headers)."""
    text = text.strip()

    def _bold_header(match: re.Match[str]) -> str:
        title = match.group(1).strip()
        if not title.startswith("**"):
            return f"**{title}**"
        return title

    text = EMOJI_HEADER.sub(_bold_header, text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text


def format_whats_new(text: str) -> str:
    return text.strip()


def md(
    locale_code: str,
    label_zh: str,
    file_code: str,
    asc_locale: str,
    entry: dict,
    *,
    needs_translation: bool,
) -> str:
    title = entry.get("title", "SecretSnap")
    subtitle = entry.get("subtitle", "")
    promo = entry.get("promotional_text", "")
    description = format_description(entry.get("description", ""))
    keywords = entry.get("keywords", "").replace(" ", "")
    whats_new = format_whats_new(entry.get("whats_new", ""))

    translation_note = ""
    if needs_translation:
        translation_note = (
            "\n\n> ⚠️ **Placeholder copy** — `market_profile: needs_translation` in "
            "`store-metadata.yaml`. Replace with native translation before publishing.\n"
        )

    return f"""# App Store Listing — SecretSnap（{label_zh}）

App Store Connect locale: **{asc_locale}** · 语言代码：**{file_code}** · 中文：**{label_zh}**

Copy each section into the matching field in App Store Connect (version localization page).{translation_note}

---

## App Name

**{title}**

## Subtitle (max 30 characters)

**{subtitle}**

---

## Promotional Text (max 170, optional — can change without new build)

{promo}

---

## Description

{description}

---

## Keywords (max 100 chars, comma-separated, no spaces after commas)

```
{keywords}
```

({len(keywords)} characters)

---

## What's New

{whats_new}
"""


def validate(locale_code: str, entry: dict) -> list[str]:
    errors: list[str] = []
    subtitle = entry.get("subtitle", "")
    promo = entry.get("promotional_text", "")
    keywords = entry.get("keywords", "").replace(" ", "")
    if len(subtitle) > 30:
        errors.append(f"{locale_code}: subtitle {len(subtitle)} > 30")
    if len(promo) > 170:
        errors.append(f"{locale_code}: promo {len(promo)} > 170")
    if len(keywords) > 100:
        errors.append(f"{locale_code}: keywords {len(keywords)} > 100")
    if ", " in keywords:
        errors.append(f"{locale_code}: keywords contain spaces after commas")
    for key in ("subtitle", "promotional_text", "description", "keywords", "whats_new"):
        if not str(entry.get(key, "")).strip():
            errors.append(f"{locale_code}: missing {key}")
    return errors


def write_index(generated: list[tuple[str, str]]) -> None:
    rows: list[str] = []
    for locale_code, filename in generated:
        label_zh = LOCALE_ZH[locale_code]
        asc = ASC_LOCALE[locale_code]
        primary = " **主要**" if locale_code == "en" else ""
        rows.append(
            f"| {label_zh}{primary} | {asc} | [`{filename}`](./{filename}) |"
        )

    content = f"""# App Store ASO Listing — Locale Index

Copy/paste fields from each file into **App Store Connect → iOS App → [Version] → [Locale]**.

**Quick paste UI:** open [`aso-paste.html`](./aso-paste.html) in a browser (one-click copy per field, ASC locale order).

**Filename format:** `{{语言代码}}-{{中文名}}.md`（例如 `ja-日语.md`）

Screenshots / App Preview: handled in **ASO-Factory** (not in these files).

Shared (all locales):

- Reviewer notes & privacy hints → [`app-store-reviewer-notes-审核备注.md`](./app-store-reviewer-notes-审核备注.md)
- Marketing URL → `{WEBSITE}/`
- Support URL → `{WEBSITE}/support`

**Canonical source:** [`iOS/data/aso/store-metadata.yaml`](../data/aso/store-metadata.yaml)

Regenerate:

```bash
cd iOS && python3 scripts/generate_aso_listings.py
```

Edit copy in `scripts/write_secretsnap_aso_metadata.py` or `data/aso/store-metadata.yaml`, then re-run.

---

## Locale → file mapping

| 中文 | App Store Connect locale | File |
|------|--------------------------|------|
{chr(10).join(rows)}

---

## Fields in each locale file

| Section | ASC field | Limit |
|---------|-----------|-------|
| App Name | Name | 30 chars (brand) |
| Subtitle | Subtitle | 30 chars |
| Promotional Text | Promotional Text | 170 chars |
| Description | Description | 4000 chars |
| Keywords | Keywords | 100 chars, commas, no spaces after commas |
| What's New | What's New in This Version | 4000 chars |
"""
    (OUT / "ASO-LOCALE-INDEX.md").write_text(content, encoding="utf-8")


def write_reviewer_notes(qa_notes: str) -> None:
    content = f"""# App Store Reviewer Notes (English — paste into App Store Connect → App Review)

{qa_notes.strip()}

---

## Privacy questionnaire hints (App Privacy)

- Data linked to user: **No** (no accounts)
- Data used to track: **No**
- Camera: **Yes** — App Functionality (in-app capture; optional intrusion snapshot)
- Microphone: **Yes** — App Functionality (voice memos)
- Photos library (read): **No** — media is captured in-app, not imported from the system library
- Purchases: via Apple / RevenueCat SDK (follow RevenueCat's ASC data disclosure guide)

---

## App Store Connect URLs (all locales)

| Field | URL |
|-------|-----|
| Marketing URL | {WEBSITE}/ |
| Support URL | {WEBSITE}/support |
| Privacy Policy | {WEBSITE}/privacy |
| Terms of Service | {WEBSITE}/terms |
"""
    (OUT / "app-store-reviewer-notes-审核备注.md").write_text(content, encoding="utf-8")


def main() -> None:
    if not ASO_MASTER.exists():
        raise SystemExit(f"Missing {ASO_MASTER}. Run write_secretsnap_aso_metadata.py first.")

    data = load_master()
    locales: dict = data.get("locales") or {}

    missing = [code for code in LOCALE_ORDER if code not in locales]
    if missing:
        raise SystemExit(f"Missing locales in store-metadata.yaml: {missing}")

    all_errors: list[str] = []
    for code in LOCALE_ORDER:
        all_errors.extend(validate(code, locales[code]))
    if all_errors:
        raise SystemExit("Validation failed:\n" + "\n".join(all_errors))

    OUT.mkdir(parents=True, exist_ok=True)
    expected_names = {listing_filename(code) for code in LOCALE_ORDER}

    for path in OUT.glob("*.md"):
        if path.name in KEEP_FILES:
            continue
        if path.name not in expected_names:
            path.unlink()

    generated: list[tuple[str, str]] = []
    for code in LOCALE_ORDER:
        entry = locales[code]
        filename = listing_filename(code)
        file_code = FILE_CODE.get(code, code)
        label_zh = LOCALE_ZH[code]
        asc = ASC_LOCALE[code]
        needs_translation = entry.get("market_profile") == "needs_translation"
        body = md(
            code,
            label_zh,
            file_code,
            asc,
            entry,
            needs_translation=needs_translation,
        )
        (OUT / filename).write_text(body, encoding="utf-8")
        generated.append((code, filename))

    qa_notes = locales.get("en", {}).get("qa_notes") or ""
    write_reviewer_notes(qa_notes)
    write_index(generated)
    write_paste_tool(locales)

    translated = sum(
        1 for code in LOCALE_ORDER
        if locales[code].get("market_profile") != "needs_translation"
    )
    print(f"Wrote {len(generated)} listing files + index + reviewer notes to {OUT}")
    print(f"  {translated} translated · {len(generated) - translated} placeholder (needs_translation)")


if __name__ == "__main__":
    main()
