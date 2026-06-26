#!/usr/bin/env python3
"""Generate App Store / Play Store ASO copy and screenshot materials for 12 locales.

Reads centralized translations from data/translations/master.csv and produces:
  - data/aso/store-metadata.yaml   — unified listing copy (title, subtitle, promo, description, keywords)
  - aso_screenshots/<locale>/      — screenshot folder scaffold or copied UITest captures

Usage:
  python3 scripts/generate_aso_assets.py
  python3 scripts/generate_aso_assets.py --copy-only          # text only, scaffold screenshot dirs
  python3 scripts/generate_aso_assets.py --capture-screenshots  # run XCUITest capture + copy ASO picks
  python3 scripts/generate_aso_assets.py --locale ja --locale ko
  python3 scripts/generate_aso_assets.py --polish              # optional LaoZhang copy polish (needs API key)

Never mix locales: each output file uses only that locale's column from master.csv (fallback: en for empty cells).
"""

from __future__ import annotations

import argparse
import csv
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
sys.path.insert(0, str(REPO / "scripts"))
sys.path.insert(0, str(ROOT / "scripts"))

from aso_metadata import ASO_MASTER, load_master as load_aso_master, save_master  # noqa: E402
from localization_config import LOCALE_DISPLAY_NAMES, SUPPORTED_LOCALES, SOURCE_LOCALE  # noqa: E402

MASTER_CSV = ROOT / "data/translations/master.csv"
ASO_DIR = ROOT / "data/aso"
# Storefront copy ships for 12 locales; th is in xcstrings but not yet in ASO matrix.
ASO_LOCALES = [loc for loc in SUPPORTED_LOCALES if loc != "th"]
ASO_SHOT_DIR = ROOT / "aso_screenshots"
SCREENSHOT_SCRIPT = ROOT / "scripts/run_localization_screenshots.sh"
DEFAULT_L10N_SHOTS = ROOT / "DerivedData/Regression/L10nScreenshots"

# App Store Connect limits
MAX_SUBTITLE = 30
MAX_PROMO = 170
MAX_DESCRIPTION = 4000
MAX_KEYWORDS = 100

BRAND = "SecretSnap"
WEBSITE = "https://secretsnap.lubanlock.app"

# ASO store frames — step_id filenames matching ASO-Factory output/secretsnap/<locale>/.
ASO_SCREENSHOT_PAGES = [
    "01_onboarding_01",
    "02_onboarding_02",
    "03_onboarding_03",
    "04_onboarding_04",
    "05_onboarding_05",
    "06_paywall",
    "07_setup",
    "08_unlock",
    "09_gallery",
    "10_gallery",
    "11_content_validity",
    "12_albums",
    "13_settings",
    "14_private_transfer",
]

# Keys pulled from master.csv to build feature bullets (order matters for narrative).
FEATURE_KEYS = [
    ("onboardingSlide1Title", "onboardingSlide1Subtitle"),
    ("onboardingSlide1Bullet1", "onboardingSlide1Bullet2", "onboardingSlide1Bullet3"),
    ("onboardingSlide2Title", "onboardingSlide2Bullet1", "onboardingSlide2Bullet2", "onboardingSlide2Bullet3"),
    ("onboardingSlide3Title", "onboardingSlide3Subtitle", "onboardingSlide3Bullet1", "onboardingSlide3Bullet3"),
    ("paywallSubtitle",),
    ("backupSummary", "importRestoreDescription"),
    ("intrusionAlert", "decoyPasswordSummary"),
    ("lockStorefrontSubtitle",),
]

# Market tone → section lead-ins and subtitle candidates (chars checked at runtime).
MARKET_PROFILE: dict[str, str] = {
    "en": "trust_ui",
    "zh-Hans": "trust_ui",
    "zh-Hant": "trust_ui",
    "ja": "trust_ui",
    "ko": "trust_ui",
    "de": "compliance_crypto",
    "fr": "compliance_crypto",
    "es": "easy_social",
    "pt": "easy_social",
    "it": "easy_social",
    "ru": "trust_ui",
    "vi": "easy_social",
}

SUBTITLE_CANDIDATES: dict[str, list[str]] = {
    "en": ["Private encrypted photo vault", "Offline vault for your media"],
    "zh-Hans": ["私密加密相册保险箱", "本地加密照片视频保险库"],
    "zh-Hant": ["私密加密相簿保險箱", "本地加密照片影片保險庫"],
    "ja": ["プライベート暗号化フォト金庫", "オフライン暗号化メディア保管"],
    "ko": ["프라이빗 암호화 사진 금고", "오프라인 암호화 미디어 보관"],
    "de": ["Verschlüsselter Foto-Tresor", "Privater Medien-Tresor lokal"],
    "fr": ["Coffre photo chiffré privé", "Coffre média chiffré hors ligne"],
    "es": ["Álbum privado cifrado local", "Bóveda segura para tus fotos"],
    "pt": ["Cofre privado criptografado", "Álbum seguro offline local"],
    "it": ["Vault privato crittografato", "Album sicuro offline locale"],
    "ru": ["Приватное зашифрованное хранилище", "Офлайн-сейф для фото и видео"],
    "vi": ["Kho ảnh riêng mã hóa", "Album bảo mật ngoại tuyến"],
}

KEYWORDS_BY_LOCALE: dict[str, str] = {
    "en": "private,photo,vault,encrypt,album,secure,offline,lock,backup,hidden",
    "zh-Hans": "私密,相册,加密,保险箱,照片,视频,离线,备份,隐藏,安全",
    "zh-Hant": "私密,相簿,加密,保險箱,照片,影片,離線,備份,隱藏,安全",
    "ja": "プライベート,写真,暗号化,金庫,アルバム,オフライン,バックアップ,セキュリティ,隠す,ロック",
    "ko": "프라이빗,사진,암호화,금고,앨범,오프라인,백업,보안,숨김,잠금",
    "de": "privat,foto,tresor,verschlüsselung,datenschutz,verstecken,album,sicher,offline,geheim",
    "fr": "privé,photo,coffre,chiffrer,album,sécurisé,hors ligne,verrou,backup,caché",
    "es": "privado,foto,bóveda,cifrar,álbum,seguro,offline,bloqueo,copia,oculto",
    "pt": "privado,foto,cofre,criptografar,álbum,seguro,offline,bloqueio,backup,oculto",
    "it": "privato,foto,vault,crittografia,album,sicuro,offline,blocco,backup,nascosto",
    "ru": "приват,фото,хранилище,шифр,альбом,безопасность,офлайн,блокировка,бэкап,скрыть",
    "vi": "riêng tư,ảnh,kho,mã hóa,album,bảo mật,ngoại tuyến,khóa,sao lưu,ẩn",
}

INTRO_BY_PROFILE: dict[str, str] = {
    "trust_ui": (
        "{brand} keeps your photos, videos, and audio in a beautiful, easy-to-use vault "
        "encrypted on your {device}. No account. No cloud. Your memories stay under your control."
    ),
    "compliance_crypto": (
        "{brand} is a locally encrypted media vault built for strict privacy: AES-256 on-device, "
        "no cloud sync, no account. Designed for users who expect transparent security and compliance."
    ),
    "easy_social": (
        "{brand} helps you hide personal photos and videos in seconds — encrypted on your phone, "
        "offline, with a clean interface. Perfect when you need privacy in everyday social situations."
    ),
}

DEVICE_LABEL: dict[str, str] = {
    "en": "iPhone",
    "zh-Hans": "iPhone",
    "zh-Hant": "iPhone",
    "ja": "iPhone",
    "ko": "iPhone",
    "de": "iPhone",
    "fr": "iPhone",
    "es": "iPhone",
    "pt": "iPhone",
    "it": "iPhone",
    "ru": "iPhone",
    "vi": "iPhone",
}

PROMO_TEMPLATE: dict[str, str] = {
    "trust_ui": "{tagline} {trial} — {encrypt_line}",
    "compliance_crypto": "{encrypt_line} {offline_line} {trial}.",
    "easy_social": "{tagline} {trial}. Hide albums in one tap — {offline_line}",
}

SCREENSHOT_CAPTIONS: dict[str, list[tuple[str, str]]] = {
    "en": [
        ("Your Private Vault", "Encrypted on your device. Never in the cloud."),
        ("Import & Organize", "Photos, videos, audio & albums"),
        ("Break-In Alerts", "Wrong password? We log it — and snap a photo."),
        ("Disguise Mode", "Decoy password opens a harmless fake vault"),
        (f"{BRAND} Pro", "7-day free trial · Backup · Full security suite"),
    ],
    "zh-Hans": [
        ("你的私密保险库", "本地加密，永不上云"),
        ("导入与整理", "照片、视频、音频与相簿"),
        ("入侵警报", "输错密码？自动记录并抓拍"),
        ("伪装模式", "诱饵密码打开无害假保险库"),
        ("SecretSnap Pro", "7 天免费试用 · 备份 · 全套安全"),
    ],
    "zh-Hant": [
        ("你的私密保險庫", "本地加密，永不上雲"),
        ("匯入與整理", "照片、影片、音訊與相簿"),
        ("入侵警報", "密碼錯誤？自動記錄並抓拍"),
        ("偽裝模式", "誘餌密碼開啟無害假保險庫"),
        ("魯班鎖 Pro", "7 天免費試用 · 備份 · 全套安全"),
    ],
    "ja": [
        ("プライベート金庫", "端末内暗号化。クラウドなし"),
        ("インポートと整理", "写真・動画・音声とアルバム"),
        ("侵入者キャプチャ", "誤パスワードを記録し撮影"),
        ("偽装モード", "偽パスワードで別の偽金庫"),
        ("SecretSnap Pro", "7日無料 · バックアップ · セキュリティ"),
    ],
    "ko": [
        ("프라이빗 금고", "기기 내 암호화. 클라우드 없음"),
        ("가져오기 및 정리", "사진, 동영상, 오디오 및 앨범"),
        ("침입자 캡처", "잘못된 비밀번호 기록 및 촬영"),
        ("위장 모드", "가짜 비밀번호로 별도 금고"),
        ("SecretSnap Pro", "7일 무료 · 백업 · 보안 기능"),
    ],
    "de": [
        ("Ihr privater Tresor", "AES-256 lokal · Keine Cloud · DSGVO-freundlich"),
        ("Import & Ordnen", "Fotos, Videos, Audio & Alben"),
        ("Einbruchsalarm", "Falsches Passwort? Protokoll & Foto."),
        ("Tarnmodus", "Täuschungs-Passwort öffnet Schein-Tresor"),
        ("SecretSnap Pro", "7 Tage gratis · Backup · Volle Sicherheit"),
    ],
    "fr": [
        ("Votre coffre privé", "Chiffrement local. Zéro cloud."),
        ("Importer & organiser", "Photos, vidéos, audio & albums"),
        ("Alerte d'intrusion", "Mauvais mot de passe ? Journal + photo."),
        ("Mode camouflage", "Mot de passe leurre → faux coffre"),
        ("SecretSnap Pro", "7 jours gratuits · Sauvegarde · Sécurité"),
    ],
    "es": [
        ("Tu bóveda privada", "Cifrado local. Sin nube."),
        ("Importar y organizar", "Fotos, videos, audio y álbumes"),
        ("Alerta de intrusión", "¿Contraseña incorrecta? Registro y foto."),
        ("Modo disfraz", "Contraseña señuelo abre bóveda falsa"),
        ("SecretSnap Pro", "7 días gratis · Copia · Seguridad"),
    ],
    "pt": [
        ("Seu cofre privado", "Criptografia local. Sem nuvem."),
        ("Importar e organizar", "Fotos, vídeos, áudio e álbuns"),
        ("Alerta de intrusão", "Senha errada? Registro e foto."),
        ("Modo disfarce", "Senha falsa abre cofre inofensivo"),
        ("SecretSnap Pro", "7 dias grátis · Backup · Segurança"),
    ],
    "it": [
        ("Il tuo vault privato", "Crittografia locale. Zero cloud."),
        ("Importa e organizza", "Foto, video, audio e album"),
        ("Avviso intrusione", "Password errata? Log e foto."),
        ("Modalità travestimento", "Password finta apre vault innocuo"),
        ("SecretSnap Pro", "7 giorni gratis · Backup · Sicurezza"),
    ],
    "ru": [
        ("Ваше личное хранилище", "Шифрование на устройстве. Без облака."),
        ("Импорт и организация", "Фото, видео, аудио и альбомы"),
        ("Оповещение о вторжении", "Неверный пароль? Журнал и снимок."),
        ("Режим маскировки", "Ложный пароль → фальшивое хранилище"),
        ("SecretSnap Pro", "7 дней бесплатно · Бэкап · Безопасность"),
    ],
    "vi": [
        ("Kho riêng của bạn", "Mã hóa trên thiết bị. Không đám mây."),
        ("Nhập & sắp xếp", "Ảnh, video, âm thanh & album"),
        ("Cảnh báo xâm nhập", "Sai mật khẩu? Ghi log & chụp ảnh."),
        ("Chế độ ngụy trang", "Mật khẩu giả mở kho an toàn"),
        ("SecretSnap Pro", "Dùng thử 7 ngày · Sao lưu · Bảo mật"),
    ],
}

WHATS_NEW: dict[str, str] = {
    "en": (
        "Welcome to SecretSnap!\n\n"
        "• Military-grade local encryption for photos, videos & audio\n"
        "• Decoy password & fake vault (Pro)\n"
        "• Intrusion alerts & emergency lock\n"
        "• Encrypted backup & restore\n"
        "• Password recovery with security questions\n"
        "• SecretSnap Pro subscriptions"
    ),
}


def load_master() -> dict[str, dict[str, str]]:
    with MASTER_CSV.open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    locales = [c for c in rows[0].keys() if c != "key"]
    data: dict[str, dict[str, str]] = {loc: {} for loc in locales}
    en_map: dict[str, str] = {}
    for row in rows:
        key = row["key"]
        en_val = (row.get(SOURCE_LOCALE) or "").strip()
        if en_val:
            en_map[key] = en_val
        for loc in locales:
            val = (row.get(loc) or "").strip()
            if val and val != en_val:
                data[loc][key] = val
            elif loc == SOURCE_LOCALE and en_val:
                data[loc][key] = en_val
            elif en_val and loc != SOURCE_LOCALE:
                # Keep empty — do not silently use English in non-en ASO copy
                pass
    data["_en_fallback"] = en_map
    return data


def t(translations: dict[str, dict[str, str]], locale: str, key: str, *, allow_en: bool = False) -> str:
    val = translations.get(locale, {}).get(key, "").strip()
    if val:
        return val
    if allow_en and locale != SOURCE_LOCALE:
        return translations["_en_fallback"].get(key, "").strip()
    return ""


def char_len(text: str) -> int:
    return len(text)


def truncate(text: str, limit: int, suffix: str = "…") -> str:
    if char_len(text) <= limit:
        return text
    cut = limit - char_len(suffix)
    return text[:cut].rstrip() + suffix


def pick_subtitle(locale: str, translations: dict[str, dict[str, str]]) -> str:
    for candidate in SUBTITLE_CANDIDATES.get(locale, SUBTITLE_CANDIDATES["en"]):
        if char_len(candidate) <= MAX_SUBTITLE:
            return candidate
    # Fallback: paywall title fragment
    frag = t(translations, locale, "paywallTitle") or t(translations, locale, "aboutTagline", allow_en=True)
    return truncate(frag, MAX_SUBTITLE, "")


def build_promo(locale: str, translations: dict[str, dict[str, str]]) -> str:
    profile = MARKET_PROFILE.get(locale, "trust_ui")
    tagline = t(translations, locale, "aboutTagline") or t(translations, locale, "onboardingSlide1Subtitle")
    trial = t(translations, locale, "paywallTry7DaysFree") or t(translations, locale, "lockStorefrontCTA")
    encrypt = t(translations, locale, "onboardingSlide1Bullet2") or t(translations, locale, "paywallSubtitle")
    offline = t(translations, locale, "onboardingSlide1Bullet3") or t(translations, locale, "onboardingSlide1Subtitle")

    template = PROMO_TEMPLATE.get(profile, PROMO_TEMPLATE["trust_ui"])
    text = template.format(
        brand=BRAND,
        tagline=tagline,
        trial=trial,
        encrypt_line=encrypt,
        offline_line=offline,
    )
    text = re.sub(r"\s+", " ", text).strip()
    return truncate(text, MAX_PROMO)


def build_intro(locale: str, translations: dict[str, dict[str, str]]) -> str:
    if locale == SOURCE_LOCALE:
        profile = MARKET_PROFILE.get(locale, "trust_ui")
        device = DEVICE_LABEL.get(locale, "iPhone")
        return INTRO_BY_PROFILE[profile].format(brand=BRAND, device=device)

    tagline = t(translations, locale, "aboutTagline")
    slide1 = t(translations, locale, "onboardingSlide1Subtitle")
    bullet1 = t(translations, locale, "onboardingSlide1Bullet1")
    bullet2 = t(translations, locale, "onboardingSlide1Bullet2")
    parts = [p for p in (tagline, slide1, bullet1, bullet2) if p]
    if parts:
        return f"{BRAND} — " + " ".join(parts[:2]) + (f" {parts[2]}" if len(parts) > 2 else "")
    return f"{BRAND} — {LOCALE_DISPLAY_NAMES.get(locale, locale)}"


def build_description(locale: str, translations: dict[str, dict[str, str]]) -> str:
    intro = build_intro(locale, translations)

    sections: list[str] = [intro, ""]

    # Privacy block
    if locale == SOURCE_LOCALE:
        profile = MARKET_PROFILE.get(locale, "trust_ui")
        sections.append(
            {
                "trust_ui": "🔒 100% ON-DEVICE PRIVACY",
                "compliance_crypto": "🔒 LOCAL ENCRYPTION & PRIVACY",
                "easy_social": "🔒 PRIVATE BY DESIGN",
            }.get(profile, "🔒 PRIVACY")
        )
    else:
        privacy_headers = {
            "zh-Hans": "🔒 100% 本地隐私",
            "zh-Hant": "🔒 100% 本地隱私",
            "ja": "🔒 100% オンデバイス・プライバシー",
            "ko": "🔒 100% 기기 내 프라이버시",
            "de": "🔒 DATENSCHUTZ & LOKALE VERSCHLÜSSELUNG",
            "fr": "🔒 100% CONFIDENTIALITÉ LOCALE",
            "es": "🔒 100% PRIVACIDAD LOCAL",
            "pt": "🔒 100% PRIVACIDADE LOCAL",
            "it": "🔒 100% PRIVACY LOCALE",
            "ru": "🔒 100% ЛОКАЛЬНАЯ КОНФИДЕНЦИАЛЬНОСТЬ",
            "vi": "🔒 100% RIÊNG TƯ TRÊN THIẾT BỊ",
        }
        sections.append(privacy_headers.get(locale, "🔒 PRIVACY"))

    privacy_bullets = [
        t(translations, locale, "onboardingSlide1Bullet1"),
        t(translations, locale, "onboardingSlide1Bullet2"),
        t(translations, locale, "onboardingSlide1Bullet3"),
        t(translations, locale, "onboardingSlide3Bullet4"),
    ]
    for b in privacy_bullets:
        if b:
            sections.append(f"• {b.lstrip('· ')}")
    sections.append("")

    # Organize
    org_header = t(translations, locale, "albums") or "Organize"
    sections.append(org_header.upper() if locale in ("en", "de") else f"📁 {org_header}")
    for key in ("importRestoreTitle", "addToAlbum", "galleryPlaceholder"):
        val = t(translations, locale, key)
        if val:
            sections.append(f"• {val}")
    sections.append("")

    # Security
    sec_header = t(translations, locale, "intrusionAlert") or t(translations, locale, "settings")
    if sec_header:
        sections.append(f"🛡 {sec_header}")
    for key in (
        "onboardingSlide2Bullet1",
        "onboardingSlide2Bullet2",
        "onboardingSlide3Bullet1",
        "onboardingSlide3Bullet3",
        "decoyPasswordSummary",
    ):
        val = t(translations, locale, key)
        if val:
            sections.append(f"• {val.lstrip('· ')}")
    sections.append("")

    # Backup
    backup_h = t(translations, locale, "backup") or t(translations, locale, "restoreBackup")
    if backup_h:
        sections.append(f"💾 {backup_h}")
    for key in ("backupSummary", "importRestoreDescription", "backupPasswordMessage"):
        val = t(translations, locale, key)
        if val:
            sections.append(f"• {val}")
    sections.append("")

    # Pro
    pro_name = t(translations, locale, "settingsSubscription") or f"{BRAND} Pro"
    sections.append(pro_name)
    sections.append(t(translations, locale, "paywallSubtitle") or "")
    for key in ("paywallTry7DaysFree", "paywallAnnual", "paywallLifetime", "paywallLegalNotice"):
        val = t(translations, locale, key)
        if val:
            sections.append(f"• {val}")
    sections.append("")

    sections.extend([
        f"Website: {WEBSITE}",
        f"Privacy: {WEBSITE}/privacy",
        f"Terms: {WEBSITE}/terms",
        f"Support: {WEBSITE}/support",
    ])

    body = "\n".join(line for line in sections if line is not None)
    body = re.sub(r"\n{3,}", "\n\n", body).strip()
    return truncate(body, MAX_DESCRIPTION)


def build_keywords(locale: str) -> str:
    raw = KEYWORDS_BY_LOCALE.get(locale, KEYWORDS_BY_LOCALE["en"])
    return truncate(raw.replace(" ", ""), MAX_KEYWORDS, "")


def build_whats_new(locale: str, translations: dict[str, dict[str, str]]) -> str:
    if locale in WHATS_NEW:
        return WHATS_NEW[locale]
    welcome = {
        "zh-Hans": f"欢迎使用 {BRAND}！",
        "zh-Hant": f"歡迎使用 {BRAND}！",
        "ja": f"{BRAND} へようこそ！",
        "ko": f"{BRAND}에 오신 것을 환영합니다!",
        "de": f"Willkommen bei {BRAND}!",
        "fr": f"Bienvenue sur {BRAND} !",
        "es": f"¡Bienvenido a {BRAND}!",
        "pt": f"Bem-vindo ao {BRAND}!",
        "it": f"Benvenuto in {BRAND}!",
        "ru": f"Добро пожаловать в {BRAND}!",
        "vi": f"Chào mừng đến với {BRAND}!",
    }.get(locale, f"Welcome to {BRAND}!")
    bullets = [
        t(translations, locale, "onboardingSlide1Bullet2"),
        t(translations, locale, "onboardingSlide3Bullet1"),
        t(translations, locale, "intrusionAlert"),
        t(translations, locale, "backupSummary"),
        t(translations, locale, "paywallTry7DaysFree"),
    ]
    lines = [welcome, ""]
    for b in bullets:
        if b:
            lines.append(f"• {b.lstrip('· ')}")
    return "\n".join(lines)


def build_locale_entry(locale: str, translations: dict[str, dict[str, str]]) -> dict:
    subtitle = pick_subtitle(locale, translations)
    promo = build_promo(locale, translations)
    description = build_description(locale, translations)
    keywords = build_keywords(locale)
    whats_new = build_whats_new(locale, translations)
    captions = SCREENSHOT_CAPTIONS.get(locale, SCREENSHOT_CAPTIONS["en"])

    missing = [
        key
        for group in FEATURE_KEYS
        for key in group
        if not t(translations, locale, key)
    ]
    qa_notes = None
    if missing and locale != SOURCE_LOCALE:
        qa_notes = (
            f"{len(missing)} UI keys missing for {locale} — "
            "run translate_master_csv.py before final ASC upload."
        )

    return {
        "display_name": LOCALE_DISPLAY_NAMES.get(locale, locale),
        "market_profile": MARKET_PROFILE.get(locale, "trust_ui"),
        "title": BRAND,
        "subtitle": subtitle,
        "promotional_text": promo,
        "description": description,
        "keywords": keywords,
        "whats_new": whats_new,
        "screenshot_captions": [
            {"headline": headline, "subline": subline} for headline, subline in captions
        ],
        "qa_notes": qa_notes,
        "limits": {
            "subtitle": {"max": MAX_SUBTITLE, "current": char_len(subtitle)},
            "promotional_text": {"max": MAX_PROMO, "current": char_len(promo)},
            "description": {"max": MAX_DESCRIPTION, "current": char_len(description)},
            "keywords": {"max": MAX_KEYWORDS, "current": char_len(keywords)},
        },
    }


def write_master_yaml(locales: list[str], translations: dict[str, dict[str, str]]) -> Path:
    ASO_DIR.mkdir(parents=True, exist_ok=True)
    existing = load_aso_master() if ASO_MASTER.exists() else {"meta": {}, "locales": {}}
    data = {
        "meta": {
            "version": 1,
            "format": "store-metadata",
            "description": "Unified App Store / Play Store listing copy for SecretSnap.",
            "generated_by": "scripts/generate_aso_assets.py",
            "source": "data/translations/master.csv",
            "fields": ["title", "subtitle", "promotional_text", "description", "keywords"],
            "app_store_limits": {
                "subtitle": MAX_SUBTITLE,
                "promotional_text": MAX_PROMO,
                "description": MAX_DESCRIPTION,
                "keywords": MAX_KEYWORDS,
            },
            "market_profiles": {loc: MARKET_PROFILE.get(loc, "trust_ui") for loc in locales},
        },
        "locales": {},
    }
    for locale in locales:
        data["locales"][locale] = build_locale_entry(locale, translations)
    # Preserve manually edited locales not regenerated this run
    for loc, entry in existing.get("locales", {}).items():
        if loc not in data["locales"]:
            data["locales"][loc] = entry
    save_master(data)
    write_aso_readme(sorted(data["locales"].keys()))
    return ASO_MASTER


def write_aso_readme(locales: list[str]) -> None:
    readme = ASO_DIR / "README.md"
    readme.write_text(
        "# ASO localized copy\n\n"
        "Single source of truth: **`store-metadata.yaml`** — one object per locale with "
        "`title`, `subtitle`, `description`, `keywords`, plus promotional text, what's new, "
        "and screenshot caption ideas.\n\n"
        "Generated by `scripts/generate_aso_assets.py` from `data/translations/master.csv`.\n"
        "Cross-reference with `Localizable.xcstrings` via `scripts/sync_aso_catalog.py`.\n\n"
        "| Locale | Market profile |\n"
        "|--------|----------------|\n"
        + "\n".join(
            f"| {loc} | {MARKET_PROFILE.get(loc, 'trust_ui')} |"
            for loc in locales
        )
        + "\n\n"
        "**Rule:** Never assign Chinese copy to English storefronts (or vice versa). "
        "Each ASC language must use its matching YAML locale block and "
        "`aso_screenshots/<locale>/` images.\n\n"
        "## Commands\n\n"
        "```bash\n"
        "python3 scripts/generate_aso_assets.py          # regenerate from master.csv\n"
        "python3 scripts/sync_aso_catalog.py --report    # limits + xcstrings coverage\n"
        "python3 scripts/sync_aso_catalog.py --export-csv  # side-by-side comparison CSV\n"
        "```\n",
        encoding="utf-8",
    )


def scaffold_screenshot_dirs(locales: list[str]) -> None:
    ASO_SHOT_DIR.mkdir(parents=True, exist_ok=True)
    readme = ASO_SHOT_DIR / "README.md"
    readme.write_text(
        "# ASO screenshot materials\n\n"
        "Each subfolder should contain **6.7\" iPhone screenshots** with UI matching that locale.\n\n"
        "## Automated capture (recommended)\n\n"
        "```bash\n"
        "cd IOS\n"
        "python3 scripts/generate_aso_assets.py --capture-screenshots\n"
        "```\n\n"
        "This runs `run_localization_screenshots.sh` (XCUITest) for all 12 languages, "
        "then copies paywall/onboarding/gallery/settings frames into these folders.\n\n"
        "## Manual fallback\n\n"
        "1. In Xcode, set Scheme → Run → Options → App Language to the target locale.\n"
        "2. Capture: Onboarding, Paywall, Gallery, Albums, Settings → Security.\n"
        "3. Save as `01_onboarding_01.png` … `14_private_transfer.png` in `aso_screenshots/<locale>/`.\n"
        "4. In **App Store Connect**, open the matching locale tab and upload only that folder's images.\n"
        "5. In **Google Play Console**, create a custom store listing per language with the same images.\n\n"
        "**Critical:** Screenshot on-screen text must match the listing language.\n",
        encoding="utf-8",
    )

    expected = "\n".join(f"  - {page}.png" for page in ASO_SCREENSHOT_PAGES)
    for locale in locales:
        loc_dir = ASO_SHOT_DIR / locale
        loc_dir.mkdir(parents=True, exist_ok=True)
        placeholder = loc_dir / "_PLACEHOLDER.txt"
        placeholder.write_text(
            f"Locale: {locale}\n"
            f"Expected screenshots:\n{expected}\n\n"
            "Run: python3 scripts/generate_aso_assets.py --capture-screenshots\n"
            "Or add PNGs manually before App Store Connect upload.\n",
            encoding="utf-8",
        )


def copy_captured_screenshots(locales: list[str], source_root: Path) -> dict[str, int]:
    counts: dict[str, int] = {}
    for locale in locales:
        src_dir = source_root / locale
        dst_dir = ASO_SHOT_DIR / locale
        dst_dir.mkdir(parents=True, exist_ok=True)
        n = 0
        if not src_dir.is_dir():
            counts[locale] = 0
            continue
        for page in ASO_SCREENSHOT_PAGES:
            src = src_dir / f"{page}.png"
            if not src.exists():
                continue
            dst = dst_dir / f"{page}.png"
            shutil.copy2(src, dst)
            n += 1
        counts[locale] = n
    return counts


def run_xcuitest_capture() -> int:
    if not SCREENSHOT_SCRIPT.exists():
        print(f"Missing {SCREENSHOT_SCRIPT}", file=sys.stderr)
        return 1
    env = os.environ.copy()
    env["L10N_SCREENSHOT_LOCALES"] = ",".join(SUPPORTED_LOCALES)
    print("Running XCUITest localization screenshots (may take 15–30 min)…")
    result = subprocess.run(
        ["bash", str(SCREENSHOT_SCRIPT)],
        cwd=ROOT,
        env=env,
    )
    return result.returncode


def optional_polish(locale: str, entry: dict) -> dict:
    try:
        from load_env import load_root_dotenv  # type: ignore
        import json
        import os
        import requests

        load_root_dotenv(REPO)
        api_key = os.getenv("LAOZHANG_API_KEY")
        if not api_key:
            return entry
        base = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
        model = os.getenv("LAOZHANG_CHAT_MODEL") or "gpt-4o-mini"
        payload = {
            "model": model,
            "messages": [
                {
                    "role": "system",
                    "content": (
                        f"Polish App Store ASO copy for {LOCALE_DISPLAY_NAMES.get(locale, locale)}. "
                        f"Keep SecretSnap brand, URLs, char limits (subtitle 30, promo 170, description 4000). "
                        f"Return ONLY a JSON object with keys: title, subtitle, promotional_text, "
                        f"description, keywords, whats_new."
                    ),
                },
                {"role": "user", "content": json.dumps(entry, ensure_ascii=False)},
            ],
            "temperature": 0.25,
        }
        r = requests.post(
            f"{base}/chat/completions",
            headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
            json=payload,
            timeout=180,
        )
        r.raise_for_status()
        polished = json.loads(r.json()["choices"][0]["message"]["content"].strip())
        entry.update({k: v for k, v in polished.items() if k in entry or k in polished})
        print(f"  Polished {locale}")
        return entry
    except Exception as e:
        print(f"  Polish skipped for {locale}: {e}")
        return entry


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate ASO copy + screenshot materials (12 locales)")
    parser.add_argument("--locale", action="append", default=[], help="Subset e.g. ja,de (default: all 12)")
    parser.add_argument("--copy-only", action="store_true", help="Text + scaffold dirs only (no simulator)")
    parser.add_argument(
        "--capture-screenshots",
        action="store_true",
        help="Run XCUITest capture then copy ASO frames into aso_screenshots/",
    )
    parser.add_argument("--screenshot-source", type=Path, default=DEFAULT_L10N_SHOTS,
                        help="Existing L10nScreenshots root (skip xcodebuild)")
    parser.add_argument("--polish", action="store_true", help="Optional LaoZhang ASO polish pass")
    args = parser.parse_args()

    locales = args.locale or ASO_LOCALES
    missing_locales = [loc for loc in locales if loc not in ASO_LOCALES]
    if missing_locales:
        print(f"Unknown locales: {missing_locales}", file=sys.stderr)
        return 1
    if len(locales) != len(set(locales)):
        print("Duplicate --locale entries", file=sys.stderr)
        return 1

    if not MASTER_CSV.exists():
        print(f"Missing {MASTER_CSV}", file=sys.stderr)
        return 1

    translations = load_master()
    master_path = write_master_yaml(locales, translations)
    print(f"Wrote {master_path} ({len(locales)} locales)")

    scaffold_screenshot_dirs(locales)

    if args.capture_screenshots:
        if not args.screenshot_source.exists():
            code = run_xcuitest_capture()
            if code != 0:
                print("XCUITest capture failed — scaffold dirs still created.", file=sys.stderr)
        counts = copy_captured_screenshots(locales, args.screenshot_source)
        for loc, n in counts.items():
            print(f"  Screenshots {loc}: {n}/{len(ASO_SCREENSHOT_PAGES)} copied → {ASO_SHOT_DIR / loc}")
    elif args.screenshot_source.exists():
        counts = copy_captured_screenshots(locales, args.screenshot_source)
        print(f"Copied existing UITest shots from {args.screenshot_source}")
        for loc, n in counts.items():
            if n:
                print(f"  {loc}: {n} images")

    if args.polish:
        data = load_aso_master()
        for loc in locales:
            data["locales"][loc] = optional_polish(loc, data["locales"][loc])
        save_master(data)

    print("\n✓ ASO asset generation complete.")
    print(f"  Copy:     {ASO_DIR}/store-metadata.yaml")
    print(f"  Screens:  {ASO_SHOT_DIR}/")
    if args.copy_only or not args.capture_screenshots:
        print("\n⚠ Screenshot reminder:")
        print("  Assign each locale's metadata + images together in App Store Connect / Play Console.")
        print("  Run with --capture-screenshots when a simulator is available.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
