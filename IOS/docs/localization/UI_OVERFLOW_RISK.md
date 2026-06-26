# UI Overflow Risk Report

> Generated: 2026-06-14 14:14 UTC
> Source: `data/translations/master.csv`
> Rule: locale length > **1.5×** English (min English length 4)

## Summary

| Metric | Value |
|--------|-------|
| Keys flagged | **280** |
| **UI 风险警告 (critical)** | **14** |
| Elevated UI risk | 44 |
| Standard overflow | 222 |

### Flags per locale

| Locale | Overflow keys | Avg max ratio |
|--------|---------------|---------------|
| zh-Hans (Simplified Chinese (zh-rCN)) | 0 | 0.00× |
| zh-Hant (Traditional Chinese (zh-rTW)) | 0 | 0.00× |
| ja (Japanese) | 0 | 0.00× |
| ko (Korean) | 0 | 0.00× |
| de (German) | 95 | 1.85× ⚠️ |
| fr (French) | 175 | 1.78× ⚠️ |
| es (Spanish) | 103 | 1.81× ⚠️ |
| pt (Portuguese) | 70 | 1.82× ⚠️ |
| it (Italian) | 69 | 1.82× ⚠️ |
| ru (Russian) | 102 | 1.89× ⚠️ |
| vi (Vietnamese) | 49 | 1.93× |

German (`de`) and Russian (`ru`) typically produce the longest strings in this app.

---

## UI 风险警告 — Critical

Keys matching **paywall**, **settings**, **button/btn** (and similar compact UI surfaces).
Verify on smallest supported iPhone width and Android narrow devices **before release**.

| Line | Key | EN (len) | Worst locale | Ratio | UI tags |
|------|-----|----------|--------------|-------|---------|
| 482 | `settingsSubscriptionActive` | Active (6) | vi (14) | **2.33×** | settings |
| 546 | `unlockButton` | Unlock (6) | ru (14) | **2.33×** | button/btn |
| 352 | `paywallPeriodWeek` | week (4) | it (9) | **2.25×** | paywall |
| 80 | `btnKeepInVault` | Keep in Vault (13) | fr (29) | **2.23×** | button/btn |
| 358 | `paywallPrivacy` | Privacy Policy (14) | fr (28) | **2.00×** | paywall |
| 360 | `paywallSave65` | Save 65% (8) | it (16) | **2.00×** | paywall |
| 365 | `paywallWeekly` | Weekly (6) | fr (12) | **2.00×** | paywall |
| 34 | `albumSettings` | Album Settings (14) | es (23) | **1.64×** | settings |
| 81 | `btnKeepOriginals` | Keep Originals (14) | fr (23) | **1.64×** | button/btn |
| 477 | `settings` | Settings (8) | de (13) | **1.62×** | settings |
| 372 | `photoPickerOpenSettings` | Open Settings (13) | fr (21) | **1.62×** | settings |
| 484 | `settingsSubscriptionSummary` | Unlock import, backup, decoy password, … (91) | fr (142) | **1.56×** | settings |
| 363 | `paywallTitle` | Unlock Your Private Vault (25) | de (39) | **1.56×** | paywall, title/label |
| 356 | `paywallPricePerWeek` | %@ / week (9) | it (14) | **1.56×** | paywall |

<details><summary>Critical — full strings</summary>

### `settingsSubscriptionActive` (line 482)
- **EN** (6): Active
- **vi** (Vietnamese) — 2.33× (14): Đang hoạt động

### `unlockButton` (line 546)
- **EN** (6): Unlock
- **ru** (Russian) — 2.33× (14): Разблокировать
- **fr** (French) — 2.17× (13): Déverrouiller
- **es** (Spanish) — 1.83× (11): Desbloquear
- **pt** (Portuguese) — 1.83× (11): Desbloquear
- **de** (German) — 1.67× (10): Entsperren

### `paywallPeriodWeek` (line 352)
- **EN** (4): week
- **it** (Italian) — 2.25× (9): settimana
- **fr** (French) — 1.75× (7): semaine

### `btnKeepInVault` (line 80)
- **EN** (13): Keep in Vault
- **fr** (French) — 2.23× (29): Conserver dans le coffre-fort
- **ru** (Russian) — 1.62× (21): Сохранить в хранилище
- **es** (Spanish) — 1.54× (20): Mantener en el Cofre

### `paywallPrivacy` (line 358)
- **EN** (14): Privacy Policy
- **fr** (French) — 2.00× (28): Politique de confidentialité
- **ru** (Russian) — 1.93× (27): Политика конфиденциальности
- **it** (Italian) — 1.79× (25): Informativa sulla privacy
- **vi** (Vietnamese) — 1.79× (25): Chính sách quyền riêng tư
- **de** (German) — 1.64× (23): Datenschutzbestimmungen
- **pt** (Portuguese) — 1.64× (23): Política de Privacidade
- **es** (Spanish) — 1.57× (22): Política de Privacidad

### `paywallSave65` (line 360)
- **EN** (8): Save 65%
- **it** (Italian) — 2.00× (16): Risparmia il 65%
- **fr** (French) — 1.75× (14): Économisez 65%
- **ru** (Russian) — 1.75× (14): Сэкономьте 65%
- **pt** (Portuguese) — 1.62× (13): Economize 65%
- **vi** (Vietnamese) — 1.62× (13): Tiết kiệm 65%

### `paywallWeekly` (line 365)
- **EN** (6): Weekly
- **fr** (French) — 2.00× (12): Hebdomadaire
- **de** (German) — 1.83× (11): Wöchentlich
- **it** (Italian) — 1.83× (11): Settimanale
- **ru** (Russian) — 1.83× (11): Еженедельно

### `albumSettings` (line 34)
- **EN** (14): Album Settings
- **es** (Spanish) — 1.64× (23): Configuración del Álbum
- **pt** (Portuguese) — 1.57× (22): Configurações do Álbum

### `btnKeepOriginals` (line 81)
- **EN** (14): Keep Originals
- **fr** (French) — 1.64× (23): Conserver les originaux

### `settings` (line 477)
- **EN** (8): Settings
- **de** (German) — 1.62× (13): Einstellungen
- **pt** (Portuguese) — 1.62× (13): Configurações

### `photoPickerOpenSettings` (line 372)
- **EN** (13): Open Settings
- **fr** (French) — 1.62× (21): Ouvrir les Paramètres
- **es** (Spanish) — 1.62× (21): Abrir Configuraciones
- **de** (German) — 1.54× (20): Einstellungen öffnen

### `settingsSubscriptionSummary` (line 484)
- **EN** (91): Unlock import, backup, decoy password, intrusion alerts, and all premium security features.
- **fr** (French) — 1.56× (142): Déverrouillez l'importation, la sauvegarde, le mot de passe leurre, les alertes d'intrusion et toutes les fonctionnalit…

### `paywallTitle` (line 363)
- **EN** (25): Unlock Your Private Vault
- **de** (German) — 1.56× (39): Schalten Sie Ihren privaten Tresor frei
- **ru** (Russian) — 1.52× (38): Разблокируйте свой приватный хранилище

### `paywallPricePerWeek` (line 356)
- **EN** (9): %@ / week
- **it** (Italian) — 1.56× (14): %@ / settimana

</details>

---

## Elevated UI risk

| Line | Key | EN (len) | Worst locale | Ratio | UI tags |
|------|-----|----------|--------------|-------|---------|
| 171 | `editSaveTitle` | Save Edits (10) | fr (29) | 2.90× | title/label |
| 369 | `photoPickerEmptyTitle` | No Media (8) | vi (20) | 2.50× | title/label |
| 63 | `backupPasswordTitle` | Backup Password (15) | es (35) | 2.33× | title/label |
| 257 | `importRestoreTitle` | Restore Backup (14) | es (32) | 2.29× | title/label |
| 578 | `whatsNewPinchTitle` | Pinch to Zoom (13) | de (29) | 2.23× | title/label |
| 178 | `emergencyLockFlipTitle` | Flip to Lock (12) | fr (26) | 2.17× | title/label |
| 575 | `whatsNewExportFixesTitle` | Export & Share Fixes (20) | es (42) | 2.10× | title/label |
| 446 | `resetVaultTitle` | Reset Vault (11) | fr (23) | 2.09× | title/label |
| 194 | `exportResultTitle` | Export Result (13) | es (27) | 2.08× | title/label |
| 407 | `recoveryNotConfiguredTitle` | No Recovery Set Up (18) | de (36) | 2.00× | title/label |
| 163 | `deselectAll` | Deselect All (12) | ru (23) | 1.92× | cta/action |
| 293 | `lockStorefrontCTA` | Start 7-Day Free Trial (22) | ru (42) | 1.91× | cta/action |
| 454 | `restoreProgressTitle` | Restoring Backup (16) | es (30) | 1.88× | title/label |
| 252 | `importLabel` | Import (6) | de (11) | 1.83× | title/label |
| 378 | `photoPickerTabPhotos` | Photos (6) | fr (11) | 1.83× | tab/nav |
| 396 | `recordingTitle` | Record Audio (12) | fr (22) | 1.83× | title/label |
| 231 | `footprintEmptyTitle` | No Footprints Yet (17) | fr (31) | 1.82× | title/label |
| 371 | `photoPickerLoadFailedTitle` | Load Failed (11) | de (20) | 1.82× | title/label |
| 254 | `importNewFilesTitle` | Import New Files (16) | fr (29) | 1.81× | title/label |
| 48 | `assetTaskFailedTitle` | Task Could Not Complete (23) | de (41) | 1.78× | title/label |
| 334 | `onboardingSlide3Title` | Disguise Mode (13) | fr (23) | 1.77× | title/label |
| 98 | `chooseExportTitle` | Choose Export Method (20) | fr (35) | 1.75× | title/label |
| 234 | `footprintLocationTitle` | Location (8) | ru (14) | 1.75× | title/label |
| 453 | `restorePasswordTitle` | Restore Password (16) | fr (28) | 1.75× | title/label |
| 467 | `selectAlbumTitle` | Choose Album (12) | fr (21) | 1.75× | cta/action, title/label |
| 197 | `exportShareTitle` | Share / Save to Files (21) | fr (36) | 1.71× | title/label |
| 294 | `lockStorefrontSubtitle` | Start your 7-day free trial to unlock m… (115) | ru (196) | 1.70× | title/label |
| 468 | `selectAll` | Select All (10) | fr (17) | 1.70× | cta/action |
| 509 | `shareImportTitle` | Import Shared Files (19) | pt (32) | 1.68× | title/label |
| 109 | `createAlbumTitle` | New Album (9) | de (15) | 1.67× | title/label |
| 434 | `renameAlbumTitle` | Rename Album (12) | ru (20) | 1.67× | title/label |
| 427 | `recoveryTitle` | Password Recovery (17) | fr (28) | 1.65× | title/label |
| 199 | `exportToPhotosTitle` | Save to Photos (14) | fr (23) | 1.64× | title/label |
| 47 | `assetTaskExportTitle` | Secure Export (13) | fr (21) | 1.62× | title/label |
| 50 | `assetTaskImportTitle` | Secure Import (13) | fr (21) | 1.62× | title/label |
| 45 | `assetTaskDeleteTitle` | Removing Assets (15) | fr (24) | 1.60× | title/label |
| 57 | `audioBadge` | Audio (5) | vi (8) | 1.60× | chip/badge/pill |
| 196 | `exportShareSubtitle` | Send via the system share sheet to othe… (45) | pt (72) | 1.60× | title/label |
| 272 | `intrusionAlertEmptyTitle` | No intrusion records (20) | fr (32) | 1.60× | title/label |
| 260 | `importVoiceSubtitle` | Record voice memos and save to your vau… (41) | fr (65) | 1.59× | title/label |
| 573 | `whatsNewEmergencyLockTitle` | Emergency Lock (14) | fr (22) | 1.57× | title/label |
| 180 | `emergencyLockUnavailable` | This device has no motion sensor, so Em… (67) | es (103) | 1.54× | tab/nav |
| 469 | `selectAllDuplicates` | Select all duplicates (21) | es (32) | 1.52× | cta/action |
| 241 | `importAudioTitle` | Import Audio from Files (23) | fr (35) | 1.52× | title/label |

---

## All overflow keys (by max ratio)

| Line | Key | EN len | Max ratio | Locales over threshold |
|------|-----|--------|-----------|------------------------|
| 30 | `adjustTint` | 4 | 4.50× | vi 4.50×, de 1.75×, ru 1.75× |
| 59 | `backup` | 6 | 3.50× | ru 3.50×, es 3.00×, fr 1.67× |
| 551 | `unpin` | 5 | 3.40× | it 3.40×, fr 1.80×, es 1.80×, ru 1.80× +1 |
| 167 | `edit` | 4 | 3.25× | ru 3.25×, de 2.50×, vi 2.25×, fr 2.00× +1 |
| 560 | `videoPlay` | 4 | 3.25× | ru 3.25×, es 2.50×, pt 2.50×, de 2.25× +1 |
| 514 | `slideshow` | 9 | 3.11× | es 3.11×, pt 2.44× |
| 162 | `deleting` | 9 | 3.00× | fr 3.00×, pt 2.89×, ru 2.11×, it 2.00× +2 |
| 319 | `onboardingSkip` | 4 | 3.00× | de 3.00×, ru 2.50× |
| 513 | `skip` | 4 | 3.00× | de 3.00×, ru 2.50×, fr 1.75× |
| 564 | `videoSpeed` | 5 | 3.00× | de 3.00×, pt 2.00×, es 1.80×, it 1.60× +1 |
| 171 | `editSaveTitle` | 10 | 2.90× | fr 2.90×, de 2.00×, ru 1.90×, es 1.70× |
| 110 | `crop` | 4 | 2.75× | de 2.75×, es 2.00×, it 2.00×, ru 2.00× |
| 228 | `flip` | 4 | 2.75× | ru 2.75×, fr 2.25×, it 2.25×, es 1.75× |
| 304 | `move` | 4 | 2.75× | de 2.75×, ru 2.75×, vi 2.25×, fr 2.00× |
| 460 | `save` | 4 | 2.75× | fr 2.75×, de 2.25×, ru 2.25×, es 1.75× |
| 517 | `sort` | 4 | 2.75× | ru 2.75×, de 2.50×, pt 2.25×, es 1.75× +1 |
| 544 | `trim` | 4 | 2.75× | de 2.75×, es 2.00×, it 2.00×, ru 2.00× |
| 125 | `decoyPasswordNotConfigured` | 7 | 2.71× | vi 2.71×, de 2.29×, pt 2.14×, es 2.00× +2 |
| 32 | `adjustWarmth` | 6 | 2.67× | vi 2.67× |
| 58 | `autoLock` | 9 | 2.67× | fr 2.67×, de 2.11×, pt 2.11×, es 2.00× +2 |
| 296 | `markerTool` | 6 | 2.67× | vi 2.67×, it 1.67× |
| 291 | `loading` | 8 | 2.62× | it 2.62× |
| 66 | `basicInfo` | 10 | 2.60× | de 2.60×, fr 2.00×, it 2.00×, pt 1.90× +3 |
| 539 | `timeoutNever` | 5 | 2.60× | vi 2.60× |
| 31 | `adjustVibrance` | 8 | 2.50× | vi 2.50×, de 1.62× |
| 172 | `editSavedCopySuffix` | 6 | 2.50× | ru 2.50×, vi 2.00×, de 1.67×, it 1.67× |
| 369 | `photoPickerEmptyTitle` | 8 | 2.50× | vi 2.50× |
| 383 | `play` | 4 | 2.50× | es 2.50×, pt 2.50×, de 2.25×, it 2.25× |
| 386 | `privacyBlur` | 4 | 2.50× | es 2.50×, de 2.25×, pt 2.00×, ru 2.00× |
| 529 | `tags` | 4 | 2.50× | fr 2.50×, es 2.25×, pt 2.25× |
| 532 | `tagsSection` | 4 | 2.50× | fr 2.50×, es 2.25×, pt 2.25× |
| 169 | `editSaveAsNew` | 11 | 2.45× | fr 2.45×, ru 1.73×, es 1.64×, de 1.55× +1 |
| 495 | `share` | 5 | 2.40× | pt 2.40×, ru 2.00×, es 1.80×, it 1.80× +1 |
| 82 | `cameraMake` | 11 | 2.36× | fr 2.36×, it 2.00×, ru 1.82×, vi 1.82× +1 |
| 458 | `rotateLeft` | 11 | 2.36× | pt 2.36×, fr 2.00×, es 1.82×, de 1.55× |
| 63 | `backupPasswordTitle` | 15 | 2.33× | es 2.33×, fr 1.73×, ru 1.73× |
| 482 | `settingsSubscriptionActive` | 6 | 2.33× | vi 2.33× |
| 496 | `shareBackup` | 12 | 2.33× | es 2.33×, ru 2.25×, fr 1.83×, pt 1.58× |
| 536 | `themeSystem` | 6 | 2.33× | ru 2.33× |
| 546 | `unlockButton` | 6 | 2.33× | ru 2.33×, fr 2.17×, es 1.83×, pt 1.83× +1 |
| 257 | `importRestoreTitle` | 14 | 2.29× | es 2.29×, de 1.93×, fr 1.71× |
| 306 | `moveTo` | 7 | 2.29× | de 2.29×, fr 1.86×, ru 1.86×, vi 1.86× |
| 558 | `videoMute` | 22 | 2.27× | it 2.27×, fr 1.59×, de 1.55× |
| 64 | `backupSaved` | 12 | 2.25× | es 2.25×, ru 2.08×, fr 1.83×, de 1.75× +1 |
| 101 | `complete` | 4 | 2.25× | pt 2.25×, vi 2.00×, fr 1.75× |
| 165 | `done` | 4 | 2.25× | pt 2.25×, vi 2.00×, fr 1.75× |
| 282 | `intrusionAlertTime` | 4 | 2.25× | vi 2.25× |
| 318 | `onboardingNext` | 4 | 2.25× | es 2.25×, fr 1.75×, pt 1.75× |
| 352 | `paywallPeriodWeek` | 4 | 2.25× | it 2.25×, fr 1.75× |
| 60 | `backupFailed` | 17 | 2.24× | ru 2.24×, es 1.82×, de 1.65×, fr 1.59× |
| 80 | `btnKeepInVault` | 13 | 2.23× | fr 2.23×, ru 1.62×, es 1.54× |
| 578 | `whatsNewPinchTitle` | 13 | 2.23× | de 2.23×, it 1.69×, ru 1.62×, es 1.54× |
| 70 | `biometricSettingFaceID` | 14 | 2.21× | ru 2.21×, pt 1.64×, fr 1.57×, es 1.57× |
| 450 | `restoreBackup` | 14 | 2.21× | ru 2.21×, es 2.00×, de 1.64×, fr 1.64× |
| 200 | `exporting` | 10 | 2.20× | it 2.20×, fr 2.10× |
| 385 | `preparing` | 10 | 2.20× | it 2.20×, fr 2.10× |
| 83 | `cameraModel` | 12 | 2.17× | fr 2.17×, it 2.00×, es 1.58× |
| 178 | `emergencyLockFlipTitle` | 12 | 2.17× | fr 2.17×, ru 2.17×, it 1.83×, es 1.75× +2 |
| 433 | `rename` | 6 | 2.17× | ru 2.17×, de 1.67× |
| 456 | `revert` | 6 | 2.17× | vi 2.17×, de 2.00× |
| 457 | `rotate` | 6 | 2.17× | fr 2.17×, pt 1.67× |
| 173 | `editSaving` | 7 | 2.14× | fr 2.14×, it 1.71×, ru 1.57× |
| 515 | `slideshowExit` | 14 | 2.14× | pt 2.14×, es 1.71×, it 1.71× |
| 71 | `biometricSettingOpticID` | 15 | 2.13× | ru 2.13×, pt 1.60×, fr 1.53×, es 1.53× |
| 72 | `biometricSettingTouchID` | 15 | 2.13× | ru 2.13×, pt 1.60×, fr 1.53×, es 1.53× |
| 575 | `whatsNewExportFixesTitle` | 20 | 2.10× | es 2.10×, pt 2.10×, it 2.10×, fr 1.95× +1 |
| 436 | `resetVault` | 11 | 2.09× | fr 2.09×, de 1.73×, es 1.64×, ru 1.64× |
| 446 | `resetVaultTitle` | 11 | 2.09× | fr 2.09×, de 1.73×, es 1.64×, ru 1.64× |
| 459 | `rotateRight` | 12 | 2.08× | pt 2.08×, fr 1.83× |
| 472 | `selectItems` | 12 | 2.08× | fr 2.08×, es 1.75× |
| 419 | `recoveryRescueEmailOptional` | 25 | 2.08× | ru 2.08×, es 1.80× |
| 136 | `deleteBackup` | 13 | 2.08× | es 2.08×, fr 1.77×, ru 1.77× |
| 193 | `exportResult` | 13 | 2.08× | es 2.08×, fr 1.92×, pt 1.77×, it 1.69× |
| 194 | `exportResultTitle` | 13 | 2.08× | es 2.08×, fr 1.92×, pt 1.77×, it 1.69× |
| 421 | `recoveryResetPassword` | 14 | 2.07× | fr 2.07×, es 1.57× |
| 13 | `abort` | 5 | 2.00× | it 2.00×, de 1.80×, es 1.60×, pt 1.60× +1 |
| 19 | `addNote` | 8 | 2.00× | de 2.00×, fr 2.00×, ru 2.00×, pt 1.75× +1 |
| 40 | `appBackupsSection` | 18 | 2.00× | es 2.00×, fr 1.83×, ru 1.83× |
| 111 | `cropFree` | 4 | 2.00× | ru 2.00× |
| 156 | `deleteRecord` | 13 | 2.00× | fr 2.00×, it 1.62× |
| 203 | `fileCount` | 10 | 2.00× | es 2.00×, pt 2.00×, fr 1.80×, ru 1.70× |
| 204 | `fileName` | 9 | 2.00× | es 2.00×, pt 1.67×, fr 1.56× |
| 205 | `fileNameSection` | 9 | 2.00× | es 2.00×, pt 1.67×, fr 1.56× |
| 206 | `fileSize` | 9 | 2.00× | es 2.00×, pt 2.00×, fr 1.89×, it 1.67× +1 |
| 358 | `paywallPrivacy` | 14 | 2.00× | fr 2.00×, ru 1.93×, it 1.79×, vi 1.79× +3 |
| 360 | `paywallSave65` | 8 | 2.00× | it 2.00×, fr 1.75×, ru 1.75×, pt 1.62× +1 |
| 365 | `paywallWeekly` | 6 | 2.00× | fr 2.00×, de 1.83×, it 1.83×, ru 1.83× |
| 407 | `recoveryNotConfiguredTitle` | 18 | 2.00× | de 2.00×, es 2.00×, pt 1.72×, fr 1.67× |
| 451 | `restoreFailed` | 18 | 2.00× | de 2.00×, fr 1.61× |
| 466 | `select` | 6 | 2.00× | fr 2.00×, es 1.83×, pt 1.67× |
| 521 | `sortFileName` | 9 | 2.00× | es 2.00×, pt 1.67×, fr 1.56× |
| 87 | `cannotUndo` | 22 | 1.95× | it 1.95×, de 1.91× |
| 289 | `keyDerivationFailed` | 21 | 1.95× | vi 1.95×, de 1.57×, it 1.52× |
| 284 | `invalidBackup` | 19 | 1.95× | ru 1.95×, fr 1.58×, es 1.53× |
| 425 | `recoverySetNewPassword` | 16 | 1.94× | fr 1.94×, es 1.69× |
| 387 | `privacyDrawHint` | 28 | 1.93× | ru 1.93×, fr 1.68× |
| 572 | `whatsNewEmergencyLockBody` | 53 | 1.92× | it 1.92×, fr 1.68×, de 1.53× |
| 96 | `chooseBackup` | 13 | 1.92× | es 1.92×, ru 1.85×, fr 1.62× |
| 163 | `deselectAll` | 12 | 1.92× | ru 1.92×, fr 1.58× |
| 326 | `onboardingSlide2Bullet2` | 34 | 1.91× | it 1.91×, es 1.76×, fr 1.71×, ru 1.59× |
| 293 | `lockStorefrontCTA` | 22 | 1.91× | ru 1.91×, de 1.77×, fr 1.64× |
| 422 | `recoverySave` | 22 | 1.91× | fr 1.91×, de 1.86×, es 1.77×, pt 1.59× +1 |
| 465 | `searching` | 10 | 1.90× | fr 1.90×, it 1.70× |
| 37 | `allFiles` | 9 | 1.89× | fr 1.89×, pt 1.89×, es 1.67× |
| 524 | `sortSize` | 9 | 1.89× | fr 1.89×, vi 1.56× |
| 112 | `cropHint` | 40 | 1.88× | de 1.88×, ru 1.62× |
| 311 | `noDuplicatesFound` | 24 | 1.88× | de 1.88× |
| 428 | `recoveryUpdate` | 24 | 1.88× | de 1.88×, fr 1.83×, es 1.75×, pt 1.58× |
| 454 | `restoreProgressTitle` | 16 | 1.88× | es 1.88×, ru 1.88×, de 1.81×, fr 1.81× |
| 561 | `videoPlayback` | 8 | 1.88× | ru 1.88× |
| 489 | `setupMismatch` | 22 | 1.86× | fr 1.86×, de 1.77×, it 1.64× |
| 18 | `accessibilityShowPassword` | 13 | 1.85× | fr 1.85× |
| 202 | `feedback` | 13 | 1.85× | fr 1.85× |
| 287 | `keepInVault` | 13 | 1.85× | fr 1.85×, de 1.62×, es 1.62×, ru 1.62× |
| 437 | `resetVaultClear` | 13 | 1.85× | fr 1.85×, de 1.69×, it 1.62×, es 1.54× |
| 114 | `cropSquare` | 6 | 1.83× | de 1.83×, vi 1.67× |
| 129 | `decoyPasswordSet` | 18 | 1.83× | fr 1.83×, de 1.61× |
| 182 | `eraserTool` | 6 | 1.83× | vi 1.83× |
| 187 | `export` | 6 | 1.83× | de 1.83× |
| 222 | `filterVideos` | 6 | 1.83× | ru 1.83× |

_… and 160 more keys. Re-run with `--json` for full export._

---

## Pre-release checklist

1. Simulator: iPhone SE (3rd gen) + iPhone 16 Pro Max, locales **de** and **ru** first.
2. Focus on **Critical** keys in Settings tabs, paywall CTAs, and toolbar buttons.
3. Android: `values-de`, `values-ru` on narrow width (360dp).
4. Re-run after copy edits:

```bash
python3 scripts/sniff_layout_risk.py --write-report
```

