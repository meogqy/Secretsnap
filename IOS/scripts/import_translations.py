#!/usr/bin/env python3
"""Import Android + ios_cn translations into Localizable.xcstrings."""

from __future__ import annotations

import csv
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
CATALOG_PATH = ROOT / "SecretSnap/Resources/Localizable.xcstrings"
EXPORT_CSV = ROOT / "data/translations/export-for-review.csv"
ZH_L10N = REPO / "ios_cn/SecretSnap/Core/Localization/L10n.swift"
ANDROID_RES = REPO / "Android/app/src/main/res"

from localization_config import ANDROID_FOLDER_TO_IOS, SUPPORTED_LOCALES  # noqa: E402

ANDROID_LOCALE_MAP = {
    folder: locale
    for folder, locale in ANDROID_FOLDER_TO_IOS.items()
    if folder != "values" and locale != "en"
}

# Manual overrides where Android / iOS names diverge but meaning matches.
MANUAL_ANDROID_TO_IOS: dict[str, str] = {
    "common_loading": "loading",
    "common_password": "password",
    "common_delete": "delete",
    "common_export": "export",
    "common_error": "error",
    "common_yes": "yes",
    "common_no": "no",
    "common_ok": "ok",
    "common_are_you_sure": "areYouSure",
    "common_cancel": "cancel",
    "common_create": "create",
    "common_rename": "rename",
    "common_try_again": "tryAgain",
    "common_continue": "continue",
    "setup_create_your_password": "setupTitle",
    "setup_enter_password": "setupEnterPassword",
    "setup_confirm_password": "setupConfirmPassword",
    "setup_password_strength_label": "setupPasswordStrength",
    "setup_button": "setupButton",
    "setup_password_strength_weak": "setupWeak",
    "setup_password_strength_moderate": "setupModerate",
    "setup_password_strength_strong": "setupStrong",
    "setup_password_match_warning": "setupMismatch",
    "unlock_title": "unlockTitle",
    "unlock_enter_password": "unlockEnterPassword",
    "unlock_button": "unlockButton",
    "unlock_wrong_password": "unlockWrongPassword",
    "gallery_placeholder": "galleryPlaceholder",
    "gallery_all_photos_label": "allFiles",
    "gallery_albums_label": "albums",
    "gallery_albums_placeholder": "albumsPlaceholder",
    "gallery_albums_create_title": "createAlbumTitle",
    "gallery_albums_rename_title": "renameAlbumTitle",
    "gallery_albums_create_placeholder": "createAlbumPlaceholder",
    "gallery_albums_select_title": "selectAlbumTitle",
    "magic_fab_new_album_label": "newAlbum",
    "import_menu_fab_label": "importLabel",
    "import_menu_new_files_title": "importNewFilesTitle",
    "import_menu_new_files_description": "importNewFilesDescription",
    "import_menu_restore_title": "importRestoreTitle",
    "import_menu_restore_description": "importRestoreDescription",
    "import_importing": "importing",
    "settings_title": "settings",
    "settings_backup": "backup",
    "settings_backup_summary": "backupSummary",
    "settings_restore_backup": "restoreBackup",
    "settings_change_password": "changePassword",
    "settings_reset_vault": "resetVault",
    "settings_reset_vault_summary": "resetVaultSummary",
    "settings_feedback": "feedback",
    "settings_about": "about",
    "settings_version": "version",
    "settings_delete_imported": "deleteImported",
    "settings_delete_imported_summary": "deleteImportedSummary",
    "settings_delete_exported": "deleteExported",
    "settings_delete_exported_summary": "deleteExportedSummary",
    "settings_theme_system": "themeSystem",
    "settings_theme_light": "themeLight",
    "settings_theme_dark": "themeDark",
    "settings_allow_screenshots": "allowScreenshots",
    "settings_allow_screenshots_summary": "allowScreenshotsSummary",
    "settings_auto_lock": "autoLock",
    "settings_timeout_immediately": "timeoutImmediately",
    "settings_timeout_one_minute": "timeoutOneMinute",
    "settings_timeout_two_minutes": "timeoutTwoMinutes",
    "settings_timeout_five_minutes": "timeoutFiveMinutes",
    "settings_timeout_ten_minutes": "timeoutTenMinutes",
    "settings_timeout_never": "timeoutNever",
    "emergency_lock_title": "emergencyLock",
    "emergency_lock_enable": "emergencyLockEnable",
    "emergency_lock_flip_title": "emergencyLockFlipTitle",
    "emergency_lock_description": "emergencyLockDescription",
    "emergency_lock_footer": "emergencyLockFooter",
    "intrusion_alert_title": "intrusionAlert",
    "intrusion_alert_enable": "intrusionAlertEnable",
    "intrusion_alert_description": "intrusionAlertDescription",
    "intrusion_alert_footer": "intrusionAlertFooter",
    "intrusion_alert_history": "intrusionAlertHistory",
    "delete_exporting": "exporting",
    "delete_deleting": "deleting",
    "multiselect_select_all": "selectAll",
    "multiselect_deselect_all": "deselectAll",
    "multiselect_move": "move",
    "multiselect_share": "share",
    "multiselect_complete": "complete",
    "viewer_details": "details",
    "viewer_file_name": "fileName",
    "viewer_import_date": "importDate",
    "viewer_file_type": "fileType",
    "viewer_file_size": "fileSize",
    "viewer_last_modified": "lastModified",
    "viewer_playback_speed": "playbackSpeed",
    "sort_import_date": "sortImportDate",
    "sort_file_name": "sortFileName",
    "sort_size": "sortSize",
    "sort_asc": "sortAsc",
    "sort_desc": "sortDesc",
    "sort_title": "sort",
    "process_preparing": "preparing",
    "process_aborted": "aborted",
    "process_some_failures": "someFailures",
}


def parse_android_strings(path: Path) -> dict[str, str]:
    if not path.exists():
        return {}
    root = ET.parse(path).getroot()
    out: dict[str, str] = {}
    for el in root.findall("string"):
        name = el.attrib.get("name")
        if name and el.text:
            out[name] = el.text
    return out


def parse_ios_cn() -> dict[str, str]:
    text = ZH_L10N.read_text(encoding="utf-8")
    entries: dict[str, str] = {}
    for m in re.finditer(
        r'static let (?P<name>`?continue`?|\w+) = "((?:\\.|[^"])*)"',
        text,
    ):
        entries[m.group("name").strip("`")] = m.group(2)
    return entries


def snake_to_camel(s: str) -> str:
    parts = s.split("_")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


def guess_ios_key(android_key: str, ios_keys: set[str]) -> str | None:
    if android_key in MANUAL_ANDROID_TO_IOS:
        return MANUAL_ANDROID_TO_IOS[android_key]

    candidates = []
    for prefix in (
        "common_",
        "setup_",
        "unlock_",
        "gallery_",
        "import_",
        "import_menu_",
        "settings_",
        "emergency_lock_",
        "intrusion_alert_",
        "multiselect_",
        "viewer_",
        "sort_",
        "process_",
        "delete_",
        "magic_fab_",
    ):
        if android_key.startswith(prefix):
            tail = android_key[len(prefix) :]
            candidates.append(snake_to_camel(tail))
            candidates.append(snake_to_camel(android_key.replace(prefix, "", 1)))

    base = snake_to_camel(android_key)
    candidates.extend([base, android_key.replace("_", "")])

    for c in candidates:
        if c in ios_keys:
            return c
    return None


def norm(s: str) -> str:
    s = s.replace("%1$d", "%lld").replace("%2$d", "%lld")
    s = s.replace("%1$s", "%@").replace("%2$s", "%@")
    s = s.replace("…", "...")
    s = re.sub(r"\s+", " ", s.strip().lower())
    return s


def android_format_to_ios(s: str) -> str:
    s = s.replace("%1$d", "%lld").replace("%2$d", "%lld")
    s = s.replace("%1$s", "%@").replace("%2$s", "%@")
    s = s.replace("\\'", "'")
    return s


def build_android_maps(ios_keys: set[str], ios_en: dict[str, str]) -> dict[str, dict[str, str]]:
    """android_key -> {locale: value} isn't needed; return locale -> {ios_key: value}."""
    android_en = parse_android_strings(ANDROID_RES / "values/strings.xml")
    en_val_to_ios: dict[str, str] = {}
    for ik, iv in ios_en.items():
        en_val_to_ios[norm(iv)] = ik

    locale_maps: dict[str, dict[str, str]] = {}

    for folder, locale in ANDROID_LOCALE_MAP.items():
        android_loc = parse_android_strings(ANDROID_RES / folder / "strings.xml")
        mapped: dict[str, str] = {}
        for akey, atrans in android_loc.items():
            ios_key = guess_ios_key(akey, ios_keys)
            if not ios_key:
                en_val = android_en.get(akey)
                if en_val:
                    ios_key = en_val_to_ios.get(norm(en_val))
            if ios_key and ios_key in ios_keys:
                mapped[ios_key] = android_format_to_ios(atrans)
        locale_maps[locale] = mapped
    return locale_maps


def main() -> None:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    strings = catalog["strings"]
    ios_keys = set(strings.keys())
    ios_en = {
        k: strings[k]["localizations"]["en"]["stringUnit"]["value"]
        for k in strings
        if "en" in strings[k].get("localizations", {})
    }

    android_maps = build_android_maps(ios_keys, ios_en)
    zh_cn = parse_ios_cn()

    stats: dict[str, int] = {}

    def should_import(existing: dict | None, en: str, incoming: str) -> bool:
        if not incoming:
            return False
        if not existing:
            return True
        unit = existing.get("stringUnit", {})
        val = unit.get("value", "")
        if not val or val == en:
            return True
        return False

    for key, entry in strings.items():
        locs = entry.setdefault("localizations", {})
        en = locs.get("en", {}).get("stringUnit", {}).get("value", "")

        if key in zh_cn and should_import(locs.get("zh-Hans"), en, zh_cn[key]):
            locs["zh-Hans"] = {
                "stringUnit": {
                    "state": "translated",
                    "value": zh_cn[key],
                }
            }
            stats["zh-Hans"] = stats.get("zh-Hans", 0) + 1

        for locale, amap in android_maps.items():
            if key in amap and should_import(locs.get(locale), en, amap[key]):
                locs[locale] = {
                    "stringUnit": {
                        "state": "translated",
                        "value": amap[key],
                    }
                }
                stats[locale] = stats.get(locale, 0) + 1

    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    # Export CSV for remaining untranslated (state new or missing)
    target_locales = [loc for loc in SUPPORTED_LOCALES if loc != "en"]
    EXPORT_CSV.parent.mkdir(parents=True, exist_ok=True)
    with EXPORT_CSV.open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        header = ["key", "en"] + target_locales
        writer.writerow(header)
        for key in sorted(strings.keys()):
            locs = strings[key].get("localizations", {})
            en = locs.get("en", {}).get("stringUnit", {}).get("value", "")
            row = [key, en]
            for loc in target_locales:
                unit = locs.get(loc, {}).get("stringUnit", {})
                val = unit.get("value", "")
                state = unit.get("state", "missing")
                if state == "translated" and val and val != en:
                    row.append(val)
                else:
                    row.append("")
            writer.writerow(row)

    print("Imported translations:")
    for loc in sorted(stats):
        print(f"  {loc}: {stats[loc]} keys")
    print(f"Wrote {CATALOG_PATH}")
    print(f"Wrote {EXPORT_CSV}")


if __name__ == "__main__":
    main()
