#!/usr/bin/env python3
"""Inject Tier-2 localization keys into Localizable.xcstrings (non-destructive merge)."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "SecretSnap/Resources/Localizable.xcstrings"

LOCALES = [
    "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi",
]

# English source + zh-Hans + ja where provided; other locales fall back to English.
NEW_ENTRIES: dict[str, dict[str, str]] = {
    "deleteAlbumConfirmMessage": {
        "en": 'Delete album "%@"?\n\nPhotos and videos inside stay in All Files.',
        "zh-Hans": "删除相册「%@」？\n\n其中的照片和视频仍保留在「全部文件」中。",
        "ja": "アルバム「%@」を削除しますか？\n\n中の写真とビデオは「すべてのファイル」に残ります。",
    },
    "deleteDuplicatesConfirmMessage": {
        "en": "Permanently delete %lld duplicate photos.",
        "zh-Hans": "永久删除 %lld 张重复照片。",
        "ja": "%lld 件の重複写真を完全に削除します。",
    },
    "resetVaultItemMedia": {
        "en": "All photos, videos, and audio",
        "zh-Hans": "所有照片、视频和音频",
        "ja": "すべての写真、ビデオ、オーディオ",
    },
    "resetVaultItemAlbums": {
        "en": "All albums, tags, and notes",
        "zh-Hans": "所有相册、标签和备注",
        "ja": "すべてのアルバム、タグ、メモ",
    },
    "resetVaultItemSecurity": {
        "en": "Password and Face ID unlock settings",
        "zh-Hans": "密码与 Face ID 解锁设置",
        "ja": "パスワードと Face ID のロック解除設定",
    },
    "resetVaultItemBackups": {
        "en": "In-app backup list (.zip files on device must be deleted manually)",
        "zh-Hans": "应用内备份列表（设备上的 .zip 文件需手动删除）",
        "ja": "アプリ内バックアップ一覧（端末上の .zip は手動で削除が必要）",
    },
    "resetVaultItemPreferences": {
        "en": "All preferences (restored to defaults)",
        "zh-Hans": "所有偏好设置（将恢复为默认值）",
        "ja": "すべての設定（初期値に戻ります）",
    },
    "resetVaultFooter": {
        "en": "You will need to set a new password, as if installing for the first time. Back up important data first.",
        "zh-Hans": "您需要重新设置密码，如同首次安装。请先备份重要数据。",
        "ja": "初回インストール時のように新しいパスワードを設定する必要があります。重要なデータは先にバックアップしてください。",
    },
    "shareExtensionPleaseWait": {
        "en": "Please wait…",
        "zh-Hans": "请稍候…",
        "ja": "お待ちください…",
    },
    "shareExtensionImportFailed": {
        "en": "Import Failed",
        "zh-Hans": "导入失败",
        "ja": "インポートに失敗しました",
    },
    "shareExtensionNoRecognizableFiles": {
        "en": "No recognizable files. Please try again.",
        "zh-Hans": "没有可识别的文件。请重试。",
        "ja": "認識できるファイルがありません。もう一度お試しください。",
    },
    "shareExtensionSentCount": {
        "en": "Sent %lld files",
        "zh-Hans": "已发送 %lld 个文件",
        "ja": "%lld 件のファイルを送信しました",
    },
    "unsupportedFileType": {
        "en": "Unsupported file type",
        "zh-Hans": "不支持的文件类型",
        "ja": "サポートされていないファイル形式です",
    },
    "whatsNewDecoyTitle": {
        "en": "Decoy Password",
        "zh-Hans": "诱饵密码",
        "ja": "おとりパスワード",
    },
    "whatsNewDecoyBody": {
        "en": "Open a separate fake vault with harmless photos when someone asks for your password. Pro required.",
        "zh-Hans": "当他人索要密码时，可打开一个装有无害照片的虚假保险库。需要 Pro。",
        "ja": "パスワードを求められたとき、無害な写真の偽ボールトを開けます。Pro が必要です。",
    },
    "whatsNewPinchTitle": {
        "en": "Pinch to Zoom",
        "zh-Hans": "双指缩放",
        "ja": "ピンチでズーム",
    },
    "whatsNewPinchBody": {
        "en": "Pinch and pan photos and videos in the viewer, just like the Photos app",
        "zh-Hans": "在查看器中双指缩放并拖动照片和视频，与「照片」应用一样",
        "ja": "「写真」アプリのように、ビューアでピンチ＆パンできます",
    },
    "whatsNewSubscriptionTitle": {
        "en": "Manage Subscription",
        "zh-Hans": "管理订阅",
        "ja": "サブスクリプションの管理",
    },
    "whatsNewSubscriptionBody": {
        "en": "Upgrade, restore purchases, and manage your plan from Settings",
        "zh-Hans": "在设置中升级、恢复购买并管理您的方案",
        "ja": "設定からアップグレード、購入の復元、プラン管理ができます",
    },
    "whatsNewExportFixesTitle": {
        "en": "Export & Share Fixes",
        "zh-Hans": "导出与分享修复",
        "ja": "エクスポートと共有の改善",
    },
    "whatsNewExportFixesBody": {
        "en": "Share and export from the media detail screen now work reliably",
        "zh-Hans": "媒体详情页的分享与导出现在更稳定",
        "ja": "メディア詳細画面からの共有とエクスポートが安定しました",
    },
    "whatsNewEmergencyLockTitle": {
        "en": "Emergency Lock",
        "zh-Hans": "紧急锁定",
        "ja": "緊急ロック",
    },
    "whatsNewEmergencyLockBody": {
        "en": "Flip your phone face-down to lock the vault instantly",
        "zh-Hans": "将手机面朝下翻转即可立即锁定保险库",
        "ja": "端末を伏せるとボールトを即座にロックします",
    },
    "paywallPricePerWeek": {
        "en": "%@ / week",
        "zh-Hans": "%@ / 周",
        "ja": "%@ / 週",
    },
    "paywallPricePerMonth": {
        "en": "%@ / month",
        "zh-Hans": "%@ / 月",
        "ja": "%@ / 月",
    },
    "paywallPricePerYear": {
        "en": "%@ / year",
        "zh-Hans": "%@ / 年",
        "ja": "%@ / 年",
    },
    "paywallPriceLifetime": {
        "en": "%@",
        "zh-Hans": "%@",
        "ja": "%@",
    },
    "paywallBilledImmediately": {
        "en": "Billed immediately",
        "zh-Hans": "立即扣款",
        "ja": "即時請求",
    },
    "paywallPeriodWeek": {
        "en": "week",
        "zh-Hans": "周",
        "ja": "週",
    },
    "paywallPeriodMonth": {
        "en": "month",
        "zh-Hans": "月",
        "ja": "月",
    },
    "paywallPeriodYear": {
        "en": "year",
        "zh-Hans": "年",
        "ja": "年",
    },
    "paywallPeriodDay": {
        "en": "%d days",
        "zh-Hans": "%d天",
        "ja": "%d日",
    },
}


def make_entry(translations: dict[str, str]) -> dict:
    localizations = {}
    en = translations["en"]
    for locale in LOCALES:
        value = translations.get(locale, en)
        localizations[locale] = {
            "stringUnit": {
                "state": "translated" if locale in translations else "needs_review",
                "value": value,
            }
        }
    return {"extractionState": "manual", "localizations": localizations}


def main() -> None:
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    strings = data.setdefault("strings", {})
    added = 0
    for key, translations in NEW_ENTRIES.items():
        if key in strings:
            print(f"skip existing: {key}")
            continue
        strings[key] = make_entry(translations)
        added += 1
        print(f"added: {key}")
    data["strings"] = dict(sorted(strings.items(), key=lambda kv: kv[0].lower()))
    CATALOG.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Done. Added {added} keys to {CATALOG}")


if __name__ == "__main__":
    main()
