#!/usr/bin/env python3
"""Write hand-crafted SecretSnap ASO copy to data/aso/store-metadata.yaml.

Capture-first product messaging (no Photos import). Run after editing copy here:

  python3 scripts/write_secretsnap_aso_metadata.py
  python3 scripts/sync_aso_catalog.py --report
"""

from __future__ import annotations

import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from aso_locale_blocks_extra import (  # noqa: E402
    EXTRA_BLOCKS,
    EXTRA_CAPTIONS,
    EXTRA_WHATS_NEW,
)
from aso_metadata import ASO_MASTER, save_master  # noqa: E402
from localization_config import LOCALE_DISPLAY_NAMES, SUPPORTED_LOCALES  # noqa: E402

MAX_SUBTITLE = 30
MAX_PROMO = 170
MAX_DESCRIPTION = 4000
MAX_KEYWORDS = 100

WEBSITE = "https://secretsnap.lubanlock.app"
SUPPORT_BLOCK = f"""Website: {WEBSITE}
Privacy: {WEBSITE}/privacy
Terms: {WEBSITE}/terms
Support: {WEBSITE}/support"""

SUBSCRIPTION_FOOTER_EN = """Plans: Weekly · Monthly · Annual (7-day free trial where available) · Lifetime
Payment charged to your Apple ID. Subscriptions auto-renew unless cancelled at least 24 hours before the end of the current period."""

QA_NOTES = """This app stores all user media encrypted locally. No login or backend account.

1. Complete onboarding → set a vault password.
2. Gallery → tap capture (+) → Photo, Video, or Audio (requires SecretSnap Pro; use Sandbox Apple ID).
3. Settings → Security: Intrusion Alert, Decoy Password, Password Recovery.
4. Subscription paywall: test Weekly / Monthly / Annual / Lifetime with Sandbox.

Intrusion Alert may capture a front-camera photo after repeated wrong passwords when enabled.
Decoy password opens a separate vault scope; Face ID / Touch ID unlocks the primary vault.
Media is captured in-app only — the app does not bulk-import from the system Photos library."""

CAPTIONS_EN = [
    {"headline": "Your Private Vault", "subline": "Encrypted on your device. Never in the cloud."},
    {"headline": "Capture & Organize", "subline": "Shoot photos, video & voice memos in-app"},
    {"headline": "Break-In Alerts", "subline": "Wrong password? We log it — and snap a photo."},
    {"headline": "Disguise Mode", "subline": "Decoy password opens a harmless fake vault"},
    {"headline": "SecretSnap Pro", "subline": "7-day free trial · Backup · Full security suite"},
]

WHATS_NEW_EN = """Welcome to SecretSnap!

• AES-256 local encryption for photos, videos & audio
• In-app capture — camera, video & voice memos
• Decoy password & fake vault (Pro)
• Intrusion alerts & emergency lock
• Encrypted backup & restore (Pro)
• SecretSnap Pro subscriptions"""


def clip(text: str, limit: int) -> str:
    text = text.strip()
    if len(text) <= limit:
        return text
    return text[: limit - 1].rstrip() + "…"


def limits_for(entry: dict[str, Any]) -> dict[str, dict[str, int]]:
    return {
        "subtitle": {"max": MAX_SUBTITLE, "current": len(entry.get("subtitle", ""))},
        "promotional_text": {"max": MAX_PROMO, "current": len(entry.get("promotional_text", ""))},
        "description": {"max": MAX_DESCRIPTION, "current": len(entry.get("description", ""))},
        "keywords": {"max": MAX_KEYWORDS, "current": len(entry.get("keywords", ""))},
    }


def build_locales() -> dict[str, dict[str, Any]]:
    """Hand-crafted ASO blocks — aligned with SecretSnap capture-only iOS app."""
    blocks: dict[str, dict[str, Any]] = {
        "en": {
            "subtitle": "Private encrypted photo vault",
            "promotional_text": "Capture photos & videos in a locked vault on your device. AES-256, zero cloud. Try SecretSnap Pro free for 7 days.",
            "description": f"""SecretSnap is a private vault for photos, videos, and audio — captured and encrypted locally on your iPhone. Your memories never touch our servers. No account. No cloud sync.

🔒 100% ON-DEVICE PRIVACY
• AES-256 encryption for every file in your vault
• Works fully offline — your data stays on this device
• Face ID / Touch ID for quick unlock
• Isolated from the system Photos library

📸 CAPTURE IN THE APP
• Shoot photos, record video, and save voice memos directly into your vault
• Organize with albums, sorting, and filters
• Set capture validity — auto-delete sensitive items after a period you choose
• Export or share decrypted copies only when you decide

🛡 ADVANCED SECURITY
• Intrusion Alert — log wrong passwords; optional front-camera snapshot
• Emergency Lock — flip your phone face-down to lock instantly
• Decoy Password (Pro) — a second password opens a separate harmless vault
• Password Recovery — security question backup if you forget your password
• Optional screenshot protection in the app switcher

💾 BACKUP & RESTORE (Pro)
• Encrypted backup files you control (Files, iCloud Drive, or external storage)
• Restore on a new device with your backup password

SECRETSNAP PRO
Subscribe to unlock the full vault:
• In-app capture, gallery, albums, export & editing
• Encrypted backup & restore
• Decoy password, intrusion alerts & emergency lock
• Duplicate scanner & gallery filters

Free: vault password, biometrics, and optional password recovery setup.

{SUBSCRIPTION_FOOTER_EN}

{SUPPORT_BLOCK}""",
            "keywords": "private,photo,vault,encrypt,capture,secure,offline,lock,backup,decoy,faceid,privacy,safe",
        },
        "zh-Hans": {
            "subtitle": "私密加密拍摄保险箱",
            "promotional_text": "在应用内拍摄照片与视频，本地 AES-256 加密，零云端、零账户。SecretSnap Pro 免费试用 7 天。",
            "description": f"""SecretSnap 是 iPhone 上的私密保险库 —— 在应用内拍摄的照片、视频和音频均本地加密保存。内容从不上传至我们的服务器。无需账户，无云端同步。

🔒 100% 本地隐私
• 保险库内文件 AES-256 加密
• 完全离线可用，数据只留在本机
• 支持面容 ID / 指纹 ID 快速解锁
• 与系统「照片」应用完全隔离

📸 应用内拍摄
• 使用内置相机拍照、录像、录制语音备忘录，直接存入保险库
• 相册、排序与筛选整理内容
• 设置拍摄有效期 —— 到期自动删除敏感内容
• 仅在您需要时解密导出或分享

🛡 高级安全
• 入侵警报 —— 记录错误密码，可选前置摄像头抓拍
• 紧急锁定 —— 翻转手机立即锁屏
• 诱饵密码（Pro）—— 第二密码打开独立的假保险库
• 密码恢复 —— 安全问题找回密码
• 可选的应用切换器截图防护

💾 加密备份（Pro）
• 导出您自行保管的加密备份文件
• 在新设备上用备份密码恢复

SECRETSNAP PRO
订阅解锁完整保险库：
• 应用内拍摄、图库、相册、导出与编辑
• 加密备份与恢复
• 诱饵密码、入侵警报与紧急锁定
• 重复照片扫描与媒体筛选

免费版：设置保险库密码、生物识别与可选密码恢复。

订阅：周 / 月 / 年（部分地区年付含 7 天免费试用）/ 终身
费用从 Apple ID 扣款；除非在当前周期结束前至少 24 小时取消，否则自动续订。

{SUPPORT_BLOCK}""",
            "keywords": "私密,加密,保险箱,照片,视频,拍摄,离线,备份,隐藏,安全,诱饵,入侵",
        },
        "zh-Hant": {
            "subtitle": "私密加密拍攝保險箱",
            "promotional_text": "在 App 內拍攝照片與影片，本地 AES-256 加密，零雲端、零帳戶。SecretSnap Pro 免費試用 7 天。",
            "description": f"""SecretSnap 是 iPhone 上的私密保險庫 —— 在 App 內拍攝的照片、影片和音訊均本地加密保存。內容從不上傳至我們的伺服器。無需帳戶，無雲端同步。

🔒 100% 本地隱私
• 保險庫內檔案 AES-256 加密
• 完全離線可用，資料只留在本機
• 支援 Face ID / Touch ID 快速解鎖
• 與系統「照片」App 完全隔離

📸 App 內拍攝
• 使用內建相機拍照、錄影、錄製語音備忘錄，直接存入保險庫
• 相簿、排序與篩選整理內容
• 設定拍攝有效期 —— 到期自動刪除敏感內容
• 僅在您需要時解密匯出或分享

🛡 進階安全
• 入侵警報 —— 記錄錯誤密碼，可選前置鏡頭抓拍
• 緊急鎖定 —— 翻轉手機立即鎖屏
• 誘餌密碼（Pro）—— 第二密碼開啟獨立的假保險庫
• 密碼恢復 —— 安全問題找回密碼
• 可選的 App 切換器截圖防護

💾 加密備份（Pro）
• 匯出您自行保管的加密備份檔
• 在新裝置上用備份密碼還原

SECRETSNAP PRO
訂閱解鎖完整保險庫：
• App 內拍攝、圖庫、相簿、匯出與編輯
• 加密備份與還原
• 誘餌密碼、入侵警報與緊急鎖定
• 重複照片掃描與媒體篩選

免費版：設定保險庫密碼、生物辨識與可選密碼恢復。

訂閱：週 / 月 / 年（部分地區年付含 7 天免費試用）/ 終身
費用從 Apple ID 扣款；除非在當前週期結束前至少 24 小時取消，否則自動續訂。

{SUPPORT_BLOCK}""",
            "keywords": "私密,加密,保險箱,照片,影片,拍攝,離線,備份,隱藏,安全,誘餌,入侵",
        },
        "ja": {
            "subtitle": "プライベート暗号化フォト金庫",
            "promotional_text": "端末内で撮影した写真・動画をAES-256で暗号化。クラウド不要。SecretSnap Proを7日間無料でお試しください。",
            "description": f"""SecretSnapは、iPhone上で撮影した写真・動画・音声をローカルに暗号化して保管するプライベート金庫です。データは当社サーバーに送信されません。アカウント不要、クラウド同期なし。

🔒 100% オンデバイス・プライバシー
• 金庫内のファイルをAES-256で暗号化
• 完全オフライン — データはこの端末のみ
• Face ID / Touch IDで素早く解除
• システムの「写真」ライブラリと完全分離

📸 アプリ内撮影
• 内蔵カメラで写真・動画・ボイスメモを直接金庫へ
• アルバム、並べ替え、フィルターで整理
• 撮影有効期限 — 期限後に自動削除
• 必要なときだけ復号して書き出し・共有

🛡 高度なセキュリティ
• 侵入警告 — 誤パスワードを記録、前面カメラ撮影（任意）
• 緊急ロック — 端末を裏返して即ロック
• 偽パスワード（Pro）— 別の無害な金庫を開く
• パスワード回復 — 秘密の質問で復旧
• App Switcherのスクリーンショット保護（任意）

💾 バックアップ（Pro）
• 自分で管理する暗号化バックアップ
• 新しい端末でバックアップパスワードから復元

SecretSnap Pro
• アプリ内撮影、ギャラリー、アルバム、書き出し
• 暗号化バックアップと復元
• 偽パスワード、侵入警告、緊急ロック
• 重複スキャナーとメディアフィルター

無料：金庫パスワード、生体認証、パスワード回復の設定。

週・月・年（年間は7日無料体験の地域あり）・永久
Apple IDに請求。24時間前までに解約しない限り自動更新。

{SUPPORT_BLOCK}""",
            "keywords": "プライベート,写真,暗号化,金庫,撮影,オフライン,バックアップ,セキュリティ,隠す,ロック,偽装",
        },
        "ko": {
            "subtitle": "프라이빗 암호화 사진 금고",
            "promotional_text": "앱에서 촬영한 사진·동영상을 AES-256으로 암호화. 클라우드 없음. SecretSnap Pro 7일 무료 체험.",
            "description": f"""SecretSnap은 iPhone에서 촬영한 사진, 동영상, 오디오를 로컬에 암호화해 보관하는 프라이빗 금고입니다. 서버로 전송되지 않습니다. 계정 불필요, 클라우드 동기화 없음.

🔒 100% 기기 내 프라이버시
• AES-256 암호화
• 완전 오프라인 — 데이터는 이 기기에만
• Face ID / Touch ID 빠른 잠금 해제
• 시스템 사진 보관함과 분리

📸 앱 내 촬영
• 내장 카메라·동영상·음성 메모를 금고에 직접 저장
• 앨범, 정렬, 필터
• 촬영 유효 기간 — 만료 후 자동 삭제
• 필요할 때만 복호화 내보내기·공유

🛡 고급 보안
• 침입 경고 — 잘못된 비밀번호 기록, 전면 카메라(선택)
• 긴급 잠금 — 기기 뒤집기
• 미끼 비밀번호(Pro) — 별도 가짜 금고
• 비밀번호 복구 — 보안 질문
• 앱 전환기 스크린샷 보호(선택)

💾 백업(Pro) — 암호화 백업 파일 직접 관리·복원

SecretSnap Pro: 촬영, 갤러리, 백업, 미끼 금고, 침입 경고 등

무료: 금고 비밀번호, 생체 인증, 비밀번호 복구 설정

주·월·년(7일 무료 체험)·평생 · Apple ID 결제 · 24시간 전 취소

{SUPPORT_BLOCK}""",
            "keywords": "프라이빗,사진,암호화,금고,촬영,오프라인,백업,보안,숨김,잠금,미끼,침입",
        },
        "de": {
            "subtitle": "Verschlüsselter Foto-Tresor",
            "promotional_text": "Fotos & Videos in der App aufnehmen — AES-256 lokal, keine Cloud. SecretSnap Pro 7 Tage kostenlos testen.",
            "description": f"""SecretSnap ist ein privater Tresor für Fotos, Videos und Audio — aufgenommen und lokal auf dem iPhone verschlüsselt. Keine Server, kein Konto, keine Cloud.

🔒 DATENSCHUTZ AUF DEM GERÄT
• AES-256-Verschlüsselung
• Vollständig offline
• Face ID / Touch ID
• Getrennt von der systemeigenen Fotos-App

📸 AUFNAHME IN DER APP
• Fotos, Video und Sprachmemos direkt in den Tresor
• Alben, Sortierung, Filter
• Aufnahme-Gültigkeit mit Auto-Löschung
• Export nur wenn Sie es wünschen

🛡 SICHERHEIT
• Einbruchsalarm mit optionalem Frontkamera-Foto
• Notfall-Sperre (Handy umdrehen)
• Täuschungs-Passwort (Pro)
• Passwort-Wiederherstellung per Sicherheitsfrage

💾 Verschlüsseltes Backup (Pro)

SecretSnap Pro: voller Tresor, Backup, Täuschung, Einbruchsalarm

Kostenlos: Tresor-Passwort, Biometrie, Wiederherstellung

Wöchentlich · Monatlich · Jährlich (7 Tage gratis) · Lifetime

{SUPPORT_BLOCK}""",
            "keywords": "privat,foto,tresor,verschlüsselung,aufnahme,offline,sicher,backup,täuschung,faceid",
        },
        "fr": {
            "subtitle": "Coffre photo chiffré privé",
            "promotional_text": "Capturez photos et vidéos dans un coffre chiffré sur l'appareil. AES-256, zéro cloud. Essai Pro 7 jours.",
            "description": f"""SecretSnap est un coffre privé pour photos, vidéos et audio — capturés et chiffrés localement sur votre iPhone. Aucun compte, aucun cloud.

🔒 100% LOCAL
• Chiffrement AES-256
• Hors ligne
• Face ID / Touch ID
• Isolé de l'app Photos système

📸 CAPTURE IN-APP
• Appareil photo, vidéo et mémos vocaux intégrés
• Albums et filtres
• Validité de capture avec suppression auto
• Export à la demande

🛡 SÉCURITÉ
• Alerte d'intrusion + photo frontale (option)
• Verrouillage d'urgence
• Mot de passe leurre (Pro)
• Récupération par question secrète

💾 Sauvegarde chiffrée (Pro)

SecretSnap Pro : capture, backup, leurre, alertes

Essai 7 jours · Hebdo · Mensuel · Annuel · À vie

{SUPPORT_BLOCK}""",
            "keywords": "privé,photo,coffre,chiffrer,capture,horsligne,sécurisé,backup,leurre,faceid",
        },
        "es": {
            "subtitle": "Álbum privado cifrado local",
            "promotional_text": "Captura fotos y vídeos en una bóveda cifrada en tu iPhone. AES-256, sin nube. Prueba Pro 7 días gratis.",
            "description": f"""SecretSnap es una bóveda privada para fotos, vídeos y audio — capturados y cifrados localmente en tu iPhone. Sin cuenta ni nube.

🔒 PRIVACIDAD LOCAL
• Cifrado AES-256 · Offline · Face ID / Touch ID
• Aislado de Fotos del sistema

📸 CAPTURA EN LA APP
• Cámara, vídeo y notas de voz integradas
• Álbumes y filtros · Validez de captura con auto-borrado

🛡 SEGURIDAD
• Alerta de intrusión · Bloqueo de emergencia
• Contraseña señuelo (Pro) · Recuperación de contraseña

💾 Copia cifrada (Pro)

SecretSnap Pro: captura, backup, señuelo, alertas

Semanal · Mensual · Anual (7 días gratis) · De por vida

{SUPPORT_BLOCK}""",
            "keywords": "privado,foto,bóveda,cifrar,captura,offline,seguro,backup,señuelo,faceid",
        },
        "pt": {
            "subtitle": "Cofre privado criptografado",
            "promotional_text": "Capture fotos e vídeos em um cofre criptografado no iPhone. AES-256, sem nuvem. Teste Pro 7 dias grátis.",
            "description": f"""SecretSnap é um cofre privado para fotos, vídeos e áudio — capturados e criptografados localmente no iPhone. Sem conta, sem nuvem.

🔒 PRIVACIDADE LOCAL
• AES-256 · Offline · Face ID / Touch ID
• Isolado do app Fotos do sistema

📸 CAPTURA NO APP
• Câmera, vídeo e notas de voz integrados
• Álbuns · Validade de captura com exclusão automática

🛡 SEGURANÇA
• Alerta de intrusão · Bloqueio de emergência
• Senha de isca (Pro) · Recuperação de senha

💾 Backup criptografado (Pro)

SecretSnap Pro: captura, backup, isca, alertas

Semanal · Mensal · Anual (7 dias grátis) · Vitalício

{SUPPORT_BLOCK}""",
            "keywords": "privado,foto,cofre,criptografar,captura,offline,seguro,backup,isca,faceid",
        },
        "it": {
            "subtitle": "Vault privato crittografato",
            "promotional_text": "Scatta foto e video in un vault crittografato sul dispositivo. AES-256, zero cloud. Prova Pro 7 giorni gratis.",
            "description": f"""SecretSnap è un vault privato per foto, video e audio — catturati e crittografati localmente su iPhone. Nessun account, nessun cloud.

🔒 PRIVACY LOCALE
• AES-256 · Offline · Face ID / Touch ID
• Isolato dall'app Foto di sistema

📸 CATTURA IN-APP
• Fotocamera, video e memo vocali integrati
• Album · Validità cattura con eliminazione automatica

🛡 SICUREZZA
• Avviso intrusione · Blocco emergenza
• Password decoy (Pro) · Recupero password

💾 Backup crittografato (Pro)

SecretSnap Pro: cattura, backup, decoy, alert

Settimanale · Mensile · Annuale (7 giorni gratis) · A vita

{SUPPORT_BLOCK}""",
            "keywords": "privato,foto,vault,crittografia,cattura,offline,sicuro,backup,decoy,faceid",
        },
        "ru": {
            "subtitle": "Офлайн-сейф для фото",
            "promotional_text": "Снимайте фото и видео в зашифрованное хранилище на устройстве. AES-256, без облака. Pro — 7 дней бесплатно.",
            "description": f"""SecretSnap — локальное зашифрованное хранилище для фото, видео и аудио, снятых в приложении. Без аккаунта и облака.

🔒 ТОЛЬКО НА УСТРОЙСТВЕ
• AES-256 · Офлайн · Face ID / Touch ID
• Отдельно от системного «Фото»

📸 СЪЁМКА В ПРИЛОЖЕНИИ
• Камера, видео и голосовые заметки
• Альбомы · Срок хранения съёмки с автоудалением

🛡 БЕЗОПАСНОСТЬ
• Оповещение о вторжении · Аварийная блокировка
• Ложный пароль (Pro) · Восстановление пароля

💾 Зашифрованная резервная копия (Pro)

SecretSnap Pro: съёмка, backup, ложный пароль, оповещения

{SUPPORT_BLOCK}""",
            "keywords": "приват,фото,хранилище,шифр,съёмка,офлайн,безопасность,backup,скрыть,faceid",
        },
        "vi": {
            "subtitle": "Kho ảnh riêng mã hóa",
            "promotional_text": "Chụp ảnh & video trong kho mã hóa trên thiết bị. AES-256, không đám mây. Dùng thử Pro 7 ngày miễn phí.",
            "description": f"""SecretSnap là kho riêng cho ảnh, video và âm thanh — chụp và mã hóa cục bộ trên iPhone. Không tài khoản, không đám mây.

🔒 RIÊNG TƯ TRÊN THIẾT BỊ
• AES-256 · Ngoại tuyến · Face ID / Touch ID
• Tách khỏi thư viện Ảnh hệ thống

📸 CHỤP TRONG APP
• Camera, quay video, ghi âm tích hợp
• Album · Thời hạn lưu bản chụp, tự xóa

🛡 BẢO MẬT
• Cảnh báo xâm nhập · Khóa khẩn cấp
• Mật khẩu giả (Pro) · Khôi phục mật khẩu

💾 Sao lưu mã hóa (Pro)

SecretSnap Pro: chụp, backup, mật khẩu giả, cảnh báo

{SUPPORT_BLOCK}""",
            "keywords": "riêngtư,ảnh,kho,mãhóa,chụp,ngoạituyến,bảomật,saolưu,ẩn,faceid",
        },
        "th": {
            "subtitle": "ตู้เซฟถ่ายภาพเข้ารหัส",
            "promotional_text": "ถ่ายรูปและวิดีโอในตู้เซฟเข้ารหัสบนเครื่อง AES-256 ไม่มีคลาวด์ ทดลอง Pro 7 วันฟรี",
            "description": f"""SecretSnap คือตู้เซฟส่วนตัวสำหรับรูป วิดีโอ และเสียง — ถ่ายและเข้ารหัสในเครื่องบน iPhone ไม่ต้องมีบัญชี ไม่มีคลาวด์

🔒 ความเป็นส่วนตัวบนอุปกรณ์
• เข้ารหัส AES-256 · ออฟไลน์ · Face ID / Touch ID
• แยกจากแอปรูปภาพของระบบ

📸 ถ่ายในแอป
• กล้อง วิดีโอ และบันทึกเสียงในตู้เซฟ
• อัลบั้ม · กำหนดอายุการเก็บแล้วลบอัตโนมัติ

🛡 ความปลอดภัย
• แจ้งเตือนการบุกรุก · ล็อกฉุกเฉิน
• รหัสผ่านหลอก (Pro) · กู้คืนรหัสผ่าน

💾 สำรองข้อมูลเข้ารหัส (Pro)

SecretSnap Pro: ถ่าย สำรอง รหัสหลอก แจ้งเตือน

{SUPPORT_BLOCK}""",
            "keywords": "ส่วนตัว,รูป,ตู้เซฟ,เข้ารหัส,ถ่าย,ออฟไลน์,สำรอง,ความปลอดภัย,ซ่อน,faceid",
        },
        **EXTRA_BLOCKS,
    }

    caption_translations: dict[str, list[dict[str, str]]] = {
        "zh-Hans": [
            {"headline": "你的私密保险库", "subline": "本地加密，永不上云"},
            {"headline": "拍摄与整理", "subline": "应用内拍照、录像与语音"},
            {"headline": "入侵警报", "subline": "输错密码？记录并抓拍"},
            {"headline": "伪装模式", "subline": "诱饵密码打开假保险库"},
            {"headline": "SecretSnap Pro", "subline": "7 天免费试用 · 备份 · 全套安全"},
        ],
        "zh-Hant": [
            {"headline": "你的私密保險庫", "subline": "本地加密，永不上雲"},
            {"headline": "拍攝與整理", "subline": "App 內拍照、錄影與語音"},
            {"headline": "入侵警報", "subline": "密碼錯誤？記錄並抓拍"},
            {"headline": "偽裝模式", "subline": "誘餌密碼開啟假保險庫"},
            {"headline": "SecretSnap Pro", "subline": "7 天免費試用 · 備份 · 全套安全"},
        ],
        "ja": [
            {"headline": "プライベート金庫", "subline": "端末内暗号化・クラウドなし"},
            {"headline": "撮影と整理", "subline": "アプリ内で写真・動画・音声"},
            {"headline": "侵入者キャプチャ", "subline": "誤パスワードを記録・撮影"},
            {"headline": "偽装モード", "subline": "偽パスワードで別金庫"},
            {"headline": "SecretSnap Pro", "subline": "7日無料 · バックアップ · セキュリティ"},
        ],
        "ko": [
            {"headline": "프라이빗 금고", "subline": "기기 내 암호화 · 클라우드 없음"},
            {"headline": "촬영과 정리", "subline": "앱에서 사진·동영상·음성"},
            {"headline": "침입자 캡처", "subline": "잘못된 비밀번호 기록·촬영"},
            {"headline": "위장 모드", "subline": "미끼 비밀번호로 가짜 금고"},
            {"headline": "SecretSnap Pro", "subline": "7일 무료 · 백업 · 보안"},
        ],
        **EXTRA_CAPTIONS,
    }

    whats_new_translations: dict[str, str] = {
        "zh-Hans": """欢迎使用 SecretSnap！

• 照片与视频本地 AES-256 加密
• 应用内拍摄 — 相机、录像、语音
• 诱饵密码与假保险库（Pro）
• 入侵警报与紧急锁定
• 加密备份与恢复（Pro）
• SecretSnap Pro 订阅""",
        "zh-Hant": """歡迎使用 SecretSnap！

• 照片與影片本地 AES-256 加密
• App 內拍攝 — 相機、錄影、語音
• 誘餌密碼與假保險庫（Pro）
• 入侵警報與緊急鎖定
• 加密備份與還原（Pro）
• SecretSnap Pro 訂閱""",
        "ja": """SecretSnapへようこそ！

• 写真・動画・音声のAES-256ローカル暗号化
• アプリ内撮影 — カメラ・動画・ボイスメモ
• 偽パスワードと別金庫（Pro）
• 侵入警告と緊急ロック
• 暗号化バックアップと復元（Pro）
• SecretSnap Pro サブスクリプション""",
        "ko": """SecretSnap에 오신 것을 환영합니다!

• 사진·동영상·오디오 AES-256 로컬 암호화
• 앱 내 촬영 — 카메라·동영상·음성 메모
• 미끼 비밀번호와 가짜 금고(Pro)
• 침입 경고와 긴급 잠금
• 암호화 백업 및 복원(Pro)
• SecretSnap Pro 구독""",
        "de": """Willkommen bei SecretSnap!

• AES-256 lokale Verschlüsselung für Fotos, Videos & Audio
• Aufnahme in der App — Kamera, Video & Sprachmemos
• Täuschungs-Passwort & Fake-Tresor (Pro)
• Einbruchsalarm & Notfall-Sperre
• Verschlüsseltes Backup & Wiederherstellung (Pro)
• SecretSnap Pro Abonnements""",
        "fr": """Bienvenue sur SecretSnap !

• Chiffrement AES-256 local pour photos, vidéos et audio
• Capture in-app — appareil photo, vidéo et mémos vocaux
• Mot de passe leurre et faux coffre (Pro)
• Alertes d'intrusion et verrouillage d'urgence
• Sauvegarde chiffrée et restauration (Pro)
• Abonnements SecretSnap Pro""",
        "es": """¡Bienvenido a SecretSnap!

• Cifrado AES-256 local para fotos, vídeos y audio
• Captura in-app — cámara, vídeo y notas de voz
• Contraseña señuelo y bóveda falsa (Pro)
• Alertas de intrusión y bloqueo de emergencia
• Copia cifrada y restauración (Pro)
• Suscripciones SecretSnap Pro""",
        "pt": """Bem-vindo ao SecretSnap!

• Criptografia AES-256 local para fotos, vídeos e áudio
• Captura no app — câmera, vídeo e notas de voz
• Senha de isca e cofre falso (Pro)
• Alertas de intrusão e bloqueio de emergência
• Backup criptografado e restauração (Pro)
• Assinaturas SecretSnap Pro""",
        "it": """Benvenuto in SecretSnap!

• Crittografia AES-256 locale per foto, video e audio
• Cattura in-app — fotocamera, video e memo vocali
• Password decoy e vault falso (Pro)
• Avvisi di intrusione e blocco di emergenza
• Backup crittografato e ripristino (Pro)
• Abbonamenti SecretSnap Pro""",
        "ru": """Добро пожаловать в SecretSnap!

• Локальное шифрование AES-256 для фото, видео и аудио
• Съёмка в приложении — камера, видео и голосовые заметки
• Ложный пароль и фальшивое хранилище (Pro)
• Оповещения о вторжении и аварийная блокировка
• Зашифрованное резервное копирование (Pro)
• Подписки SecretSnap Pro""",
        "vi": """Chào mừng đến với SecretSnap!

• Mã hóa AES-256 cục bộ cho ảnh, video và âm thanh
• Chụp trong app — camera, quay video và ghi âm
• Mật khẩu giả và kho giả (Pro)
• Cảnh báo xâm nhập và khóa khẩn cấp
• Sao lưu mã hóa và khôi phục (Pro)
• Gói đăng ký SecretSnap Pro""",
        "th": """ยินดีต้อนรับสู่ SecretSnap!

• เข้ารหัส AES-256 ในเครื่องสำหรับรูป วิดีโอ และเสียง
• ถ่ายในแอป — กล้อง วิดีโอ และบันทึกเสียง
• รหัสผ่านหลอกและตู้เซฟปลอม (Pro)
• แจ้งเตือนการบุกรุกและล็อกฉุกเฉิน
• สำรองข้อมูลเข้ารหัสและกู้คืน (Pro)
• การสมัคร SecretSnap Pro""",
        **EXTRA_WHATS_NEW,
    }

    market_profiles = {
        "en": "trust_ui", "zh-Hans": "trust_ui", "zh-Hant": "trust_ui",
        "ja": "trust_ui", "ko": "trust_ui", "de": "compliance_crypto",
        "fr": "compliance_crypto", "es": "easy_social", "pt": "easy_social",
        "it": "easy_social", "ru": "trust_ui", "vi": "easy_social", "th": "trust_ui",
        # South Asian
        "hi": "trust_ui", "bn": "trust_ui", "pa": "trust_ui", "mr": "trust_ui",
        "ml": "trust_ui", "ta": "trust_ui", "te": "trust_ui", "kn": "trust_ui",
        "gu": "trust_ui", "or": "trust_ui",
        # European
        "pl": "compliance_crypto", "nl": "compliance_crypto", "cs": "compliance_crypto",
        "hr": "trust_ui", "ro": "trust_ui", "sv": "compliance_crypto",
        "sk": "compliance_crypto", "sl": "trust_ui", "uk": "trust_ui", "el": "trust_ui",
        "hu": "trust_ui", "da": "compliance_crypto", "fi": "compliance_crypto",
        "nb": "compliance_crypto", "ca": "easy_social",
        # Other
        "tr": "easy_social", "ms": "easy_social", "id": "easy_social",
    }

    locales: dict[str, dict[str, Any]] = {}
    for loc in SUPPORTED_LOCALES:
        base = blocks.get(loc, blocks["en"])
        entry = {
            "display_name": LOCALE_DISPLAY_NAMES.get(loc, loc),
            "market_profile": market_profiles.get(loc, "trust_ui"),
            "title": "SecretSnap",
            "subtitle": clip(base["subtitle"], MAX_SUBTITLE),
            "promotional_text": clip(base["promotional_text"], MAX_PROMO),
            "description": clip(base["description"], MAX_DESCRIPTION),
            "keywords": clip(base["keywords"].replace(" ", ""), MAX_KEYWORDS),
            "whats_new": whats_new_translations.get(loc, WHATS_NEW_EN),
            "screenshot_captions": caption_translations.get(loc, CAPTIONS_EN),
            "qa_notes": QA_NOTES if loc == "en" else None,
        }
        entry["limits"] = limits_for(entry)
        locales[loc] = entry
    return locales


def main() -> None:
    data = {
        "meta": {
            "version": 2,
            "format": "store-metadata",
            "description": "SecretSnap App Store ASO — capture-first, hand-crafted copy.",
            "generated_by": "scripts/write_secretsnap_aso_metadata.py",
            "fields": [
                "title", "subtitle", "promotional_text", "description",
                "keywords", "whats_new", "screenshot_captions", "qa_notes",
            ],
            "app_store_limits": {
                "subtitle": MAX_SUBTITLE,
                "promotional_text": MAX_PROMO,
                "description": MAX_DESCRIPTION,
                "keywords": MAX_KEYWORDS,
            },
        },
        "locales": build_locales(),
    }
    save_master(data, ASO_MASTER)
    print(f"Wrote {ASO_MASTER.relative_to(ROOT)} ({len(data['locales'])} locales)")

    over = []
    for loc, entry in data["locales"].items():
        for field, lim in entry.get("limits", {}).items():
            if lim["current"] > lim["max"]:
                over.append(f"{loc}.{field}: {lim['current']}/{lim['max']}")
    if over:
        print("WARNING — over App Store limits:", file=sys.stderr)
        for line in over:
            print(f"  {line}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
