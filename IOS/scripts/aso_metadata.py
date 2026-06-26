"""Shared ASO store-metadata helpers (YAML master file)."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any

try:
    import yaml
except ImportError:
    yaml = None  # type: ignore

ROOT = Path(__file__).resolve().parents[1]
ASO_MASTER = ROOT / "data/aso/store-metadata.yaml"

SECTION_ALIASES = {
    "title": "APP NAME",
    "subtitle": "SUBTITLE",
    "promotional_text": "PROMOTIONAL TEXT",
    "description": "DESCRIPTION",
    "keywords": "KEYWORDS",
    "whats_new": "WHAT'S NEW",
}

CAPTION_SECTION = "SCREENSHOT CAPTIONS"


def _require_yaml() -> Any:
    if yaml is None:
        raise RuntimeError("PyYAML is required: pip install pyyaml")
    return yaml


def section_text(sections: dict[str, str], prefix: str) -> str:
    upper = prefix.upper()
    for key, value in sections.items():
        if key.upper().startswith(upper):
            return value.strip()
    return ""


def parse_legacy_txt(path: Path) -> dict[str, Any]:
    """Parse legacy data/aso/<locale>.txt into a locale object."""
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()
    locale = path.stem
    display_name = None
    qa_notes = None
    for line in lines:
        if line.startswith("# Locale code:"):
            locale = line.split(":", 1)[1].strip()
        if line.startswith("# QA:"):
            qa_notes = line[2:].strip()
        m = re.match(r"# SecretSnap — App Store / Play Store ASO \((.+)\)", line)
        if m:
            display_name = m.group(1)

    sections: dict[str, str] = {}
    current: str | None = None
    buf: list[str] = []
    section_re = re.compile(r"^=== (.+?) ===\s*$")
    for line in lines:
        if line.startswith("#") and not line.startswith("# QA"):
            continue
        m = section_re.match(line.strip())
        if m:
            if current is not None:
                sections[current] = "\n".join(buf).strip("\n")
            current = m.group(1)
            buf = []
        elif current is not None:
            buf.append(line)
    if current is not None:
        sections[current] = "\n".join(buf).strip("\n")

    captions: list[dict[str, str]] = []
    cap_raw = section_text(sections, CAPTION_SECTION)
    for line in cap_raw.splitlines():
        m = re.match(r"\d+\.\s*(.+?)\s*—\s*(.+)", line.strip())
        if m:
            captions.append({"headline": m.group(1).strip(), "subline": m.group(2).strip()})

    return {
        "display_name": display_name,
        "title": section_text(sections, SECTION_ALIASES["title"]),
        "subtitle": section_text(sections, SECTION_ALIASES["subtitle"]),
        "promotional_text": section_text(sections, SECTION_ALIASES["promotional_text"]),
        "description": section_text(sections, SECTION_ALIASES["description"]),
        "keywords": section_text(sections, SECTION_ALIASES["keywords"]),
        "whats_new": section_text(sections, SECTION_ALIASES["whats_new"]),
        "screenshot_captions": captions,
        "qa_notes": qa_notes,
    }


def load_master(path: Path = ASO_MASTER) -> dict[str, Any]:
    y = _require_yaml()
    if not path.exists():
        return {"meta": {"version": 1}, "locales": {}}
    return y.safe_load(path.read_text(encoding="utf-8")) or {"meta": {}, "locales": {}}


def _yaml_represent_str(dumper: Any, data: str) -> Any:
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)


def save_master(data: dict[str, Any], path: Path = ASO_MASTER) -> None:
    y = _require_yaml()
    y.add_representer(str, _yaml_represent_str)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        y.dump(data, allow_unicode=True, sort_keys=False, default_flow_style=False, width=100),
        encoding="utf-8",
    )


def locale_entry(data: dict[str, Any], locale: str) -> dict[str, Any]:
    return data.setdefault("locales", {}).setdefault(locale, {})


def migrate_txt_dir(txt_dir: Path) -> dict[str, Any]:
    from localization_config import LOCALE_DISPLAY_NAMES, SUPPORTED_LOCALES  # noqa: E402

    locales: dict[str, Any] = {}
    checksums: dict[str, int] = {}
    for loc in SUPPORTED_LOCALES:
        path = txt_dir / f"{loc}.txt"
        if not path.exists():
            continue
        parsed = parse_legacy_txt(path)
        parsed.setdefault("display_name", LOCALE_DISPLAY_NAMES.get(loc, loc))
        locales[loc] = parsed
        checksums[loc] = len(path.read_text(encoding="utf-8"))

    return {
        "meta": {
            "version": 1,
            "format": "store-metadata",
            "description": "Unified App Store / Play Store listing copy for SecretSnap.",
            "fields": ["title", "subtitle", "promotional_text", "description", "keywords"],
            "migration_source": "data/aso/*.txt",
            "source_checksum_bytes": checksums,
        },
        "locales": locales,
    }
