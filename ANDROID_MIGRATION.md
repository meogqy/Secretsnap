# Android Feature Parity & Migration Plan

**Project:** Luban Lock (Private Album)  
**Reference platform:** iOS (`iOS/SecretSnap/`)  
**Target platform:** Android (`Android/app/`)  
**Last reviewed:** 2026-06-15

This document compares the Android codebase against the iOS reference implementation for the four core security features, identifies platform-specific engineering challenges, and proposes a prioritized migration roadmap.

---

## Executive Summary

Android already implements **three of four** core security features at production quality:

| Feature | Android | iOS | Parity |
|---------|---------|-----|--------|
| Local Encryption | ✅ VMK + AES-CBC v2 | ✅ VMK + AES-CBC v2 | **High** |
| Intruder Alert | ✅ CameraX front capture | ✅ AVFoundation front capture | **Medium** (gaps below) |
| Decoy Password | ❌ Not implemented | ✅ Separate vault scope | **None** |
| Encrypted Backups | ✅ V5 ZIP (cross-compatible) | ✅ V5 ZIP | **High** |

The **single largest functional gap** is **Decoy Password**. Everything else is refinement, security hardening, or secondary iOS-only features (password recovery, premium gating, share extension polish).

Both platforms share the same Photok-derived crypto architecture (VMK model, PBKDF2-HMAC-SHA256 at 100k iterations, AES-CBC file format v2, backup format V5). Cross-platform backup restore for the **primary vault** should work today.

---

## 1. Gap Analysis

### 1.1 Local Encryption

#### iOS implementation

| Component | Path |
|-----------|------|
| Crypto engine | `iOS/SecretSnap/Core/Crypto/CbcCryptoEngine.swift` |
| Vault orchestration | `iOS/SecretSnap/Core/Crypto/VaultService.swift` |
| File I/O | `iOS/SecretSnap/Services/VaultFileStorage.swift` |
| Session | `iOS/SecretSnap/Core/Crypto/SessionRepository.swift` |
| Media pipeline | `iOS/SecretSnap/Services/PhotoRepository.swift` |

- **VMK** (256-bit vault master key) wrapped by password, biometric, or decoy protection records.
- Encrypted blobs: `.crypt`, `.crypt.tn`, `.crypt.vp`.
- Storage: `Application Support/vault/` (primary), `Application Support/vault-decoy/` (decoy).
- Writes use **Data Protection** (`.completeFileProtection`).

#### Android implementation

| Component | Path |
|-----------|------|
| Crypto engine | `Android/.../encryption/domain/crypto/CbcCryptoEngine.kt` |
| Vault orchestration | `Android/.../encryption/domain/VaultService.kt` |
| File I/O | `Android/.../io/VaultFileStorage.kt` |
| Session | `Android/.../encryption/domain/SessionRepository.kt` |
| Media pipeline | `Android/.../model/repositories/PhotoRepository.kt` |

- Same VMK + AES-CBC v2 scheme; legacy GCM migration path preserved.
- Storage: app **internal storage** via `Context.openFileOutput(..., MODE_PRIVATE)`.
- Room database (`PhotokDatabase`) for metadata; no scope separation.

#### Gaps

| Gap | Severity | Notes |
|-----|----------|-------|
| No decoy vault scope | **Critical** | iOS has `VaultScope` (`.primary` / `.decoy`) with separate file trees and SwiftData containers. Android has a single vault. |
| No file-level device encryption flag equivalent | Low | iOS `.completeFileProtection` locks files when device is locked. Android relies on FDE/FBE at OS level; internal storage is app-private but not explicitly tagged. |
| `VaultProtectionType` stub | Medium | Android enum has `// Recovery Key` comment only — no recovery-key protection type. iOS has `PasswordRecoveryService` instead. |

---

### 1.2 Intruder Alert (Intrusion Alert)

#### iOS implementation

| Component | Path |
|-----------|------|
| Service | `iOS/SecretSnap/Services/IntrusionAlertService.swift` |
| Camera capture | `FrontCameraCapturer` in same file (AVFoundation) |
| Settings UI | `iOS/SecretSnap/Features/Settings/SecurityFeatureViews.swift` |
| Trigger | `iOS/SecretSnap/App/AppCoordinator.swift` on failed password unlock |

- Storage: `Application Support/IntrusionAlerts/` + `index.json`.
- Retention: **100 records max** + **30-day rolling window**; launch maintenance prunes orphans.
- Camera: `AVCaptureSession` + `AVCapturePhotoOutput`, 0.6s warm-up, 8s timeout.
- Premium-gated via `PremiumFeatureGate.intercept(.intrusionCapture)`.
- Triggered on **wrong password only** (not biometric cancel/failure).

#### Android implementation

| Component | Path |
|-----------|------|
| Service | `Android/.../security/IntrusionAlertService.kt` |
| Camera capture | `Android/.../security/IntrusionCameraCapture.kt` (CameraX) |
| Settings UI | `Android/.../security/IntrusionRecordsSheet.kt` |
| Trigger | `Android/.../unlock/ui/UnlockViewModel.kt` on password failure |

- Storage: `filesDir/intrusion_alerts/` + `index.json`.
- Retention: **100 records max only** — no 30-day age-out.
- Camera: CameraX `ImageCapture` with `CAPTURE_MODE_MINIMIZE_LATENCY`, 300ms delay before capture.
- Hardcoded Chinese note: `"密码解锁失败"` (line 57 of `IntrusionAlertService.kt`).
- Requires `LifecycleOwner` — capture silently skipped if null or fragment destroyed.
- No premium gate (Android has no subscription layer yet).

#### Gaps

| Gap | Severity | Notes |
|-----|----------|-------|
| Missing 30-day retention policy | Medium | iOS `IntrusionRetentionPolicy.maxRecordAge`; Android only caps count. |
| Lifecycle-bound camera capture | **High** | `attachPhotoIfPossible` returns early when `lifecycleOwner == null`. Failed unlock during configuration changes may log attempt without photo. |
| No camera warm-up / timeout | Medium | iOS waits 600ms and enforces 8s timeout; Android fires immediately after 300ms delay. |
| Hardcoded localized string | Low | Should use `R.string.*` resources. |
| No launch maintenance / orphan cleanup | Low | iOS runs `performLaunchMaintenance()` on cold start. |
| No premium gating | Low (product) | iOS gates behind Pro subscription. |

---

### 1.3 Decoy Password

#### iOS implementation

| Component | Path |
|-----------|------|
| Vault logic | `VaultService.swift` — `VaultProtectionType.decoyPassword` |
| Settings UI | `SecurityFeatureViews.swift` — `DecoyPasswordSettingsView` |
| Scoped storage | `VaultFileStorage.swift` → `vault-decoy/` |
| Scoped database | `VaultDataStore.swift` → `decoy.store` (SwiftData) |
| Unlock flow | Primary password tried first, then decoy → returns `(VaultSession, .decoy)` |
| Validation | Decoy password cannot match primary (`CryptoError.passwordSameAsPrimary`) |
| Session behavior | Decoy sessions hide primary security settings; premium-gated |

#### Android implementation

**Not implemented.**

- `VaultProtectionType.kt` defines only `Password` and `Biometric`.
- Zero Kotlin references to decoy, fake vault, or honeypot logic.
- Stale onboarding strings in some locales (de, ja, ko, fr, it) still advertise decoy as “(Pro)” — **misleading**.

#### Gaps

| Gap | Severity | Notes |
|-----|----------|-------|
| Entire decoy feature missing | **Critical** | Largest functional delta vs iOS. |
| No `VaultScope` abstraction | **Critical** | Required foundation for decoy and any future multi-vault designs. |
| Stale localized marketing copy | Medium | Remove or gate until implemented. |

---

### 1.4 Encrypted Backups

#### iOS implementation

| Component | Path |
|-----------|------|
| Backup service | `iOS/SecretSnap/Services/BackupService.swift` |
| Settings UI | `iOS/SecretSnap/Features/Settings/SettingsView.swift` |
| Format | `BackupMetaV5` — `meta.json` + encrypted `.crypt` blobs (store-only, no re-encryption) |

- Export path: `Documents/Backups/` (user-visible via Files app / iTunes sharing).
- Password = primary vault password; VMK unwrapped from `wrappedVMK` in metadata.
- Premium-gated.

#### Android implementation

| Component | Path |
|-----------|------|
| Backup strategy | `Android/.../backup/domain/BackupStrategyImpl.kt` |
| Metadata | `Android/.../backup/data/BackupMetaData.kt` (V1–V5) |
| Restore | `RestoreBackupV1.kt` … `RestoreBackupV5.kt` |
| UI | `BackupViewModel.kt`, `SettingsScreen.kt` |

- Export/import via **Storage Access Framework** (`CreateDocument` / `OpenDocument`).
- Same V5 structure; cross-platform restore with iOS backups is explicitly supported in code comments.
- No premium gate.

#### Gaps

| Gap | Severity | Notes |
|-----|----------|-------|
| SAF-only export UX | Low | Different UX from iOS Files integration; functionally equivalent. |
| `android:allowBackup="true"` in manifest | **High (security)** | Enables Android Auto Backup of app data to Google cloud — undesirable for a vault app. Should be `false` with explicit backup rules. |
| Decoy vault not included in backups | N/A today | When decoy is implemented, decide whether backups are primary-only or scope-aware. |
| No automatic / cloud backup | None | Both platforms are manual-only by design. |

---

### 1.5 Secondary iOS Features (Out of Scope but Noted)

These exist on iOS and are absent or incomplete on Android. They are not part of the four core features but affect overall product parity.

| Feature | iOS | Android |
|---------|-----|---------|
| Password recovery (security Q&A) | ✅ `PasswordRecoveryService.swift` | ❌ |
| Premium / subscription (RevenueCat) | ✅ | ❌ |
| Share extension (App Group import) | ❌ Removed | Partial — `ACTION_SEND` intent in `MainActivity.kt` |
| In-app camera capture to vault | ✅ `CameraCapturePicker` | ❌ |
| Emergency lock (flip phone) | ✅ | ✅ `EmergencyLockMonitor` |
| Screenshot blocking | ✅ `.privacySensitive()` | ✅ `FLAG_SECURE` |
| Hide app icon / stealth launcher | — | ✅ `StealthLauncher` |

---

## 2. Platform-Specific Challenges

### 2.1 File Access — Scoped Storage vs iOS File System

```mermaid
flowchart LR
    subgraph iOS
        AS[Application Support/vault/]
        DOC[Documents/Backups/]
        SP[Security-scoped URLs for import]
    end
    subgraph Android
        INT[Internal storage MODE_PRIVATE]
        SAF[SAF URIs for import/export]
        MS[MediaStore delete for originals]
    end
    AS -->|completeFileProtection| ENC[Encrypted .crypt files]
    INT --> ENC
    DOC -->|UIFileSharingEnabled| USER[User-visible backups]
    SAF --> USER
```

| Concern | iOS | Android | Migration impact |
|---------|-----|---------|------------------|
| Vault storage location | `Application Support/` — app sandbox, not user-browsable | `context.filesDir` / `openFileOutput` — equivalent sandbox | **Low** — current Android approach is correct. |
| External import | `startAccessingSecurityScopedResource()` on picked files | `ContentResolver` + SAF `OpenDocument` / `OpenMultipleDocuments` | **Low** — already implemented in `IO.kt`, `ImportMenuBottomSheet.kt`. |
| Backup export | Direct write to `Documents/Backups/` | User picks destination URI via `CreateDocument` | **Low** — UX difference only. |
| Decoy isolation | Separate directory + database per scope | Single flat namespace | **High** — requires new directory layout (`vault-decoy/`) and Room database strategy (second DB file or schema prefix). |
| File protection at rest | Explicit Data Protection class per write | Relies on Android FBE; no per-file API | **Low** — document as platform limitation; consider `Context.MODE_PRIVATE` + avoid external storage for vault. |
| Auto cloud backup | Disabled by app design (local only) | `allowBackup="true"` in manifest | **High** — fix immediately; add `backup_rules.xml` excluding vault paths. |

**Android action items for file access:**

1. Set `android:allowBackup="false"` (or scoped `fullBackupContent` / `dataExtractionRules` exclusions).
2. For decoy: mirror iOS layout — `filesDir/vault/` and `filesDir/vault-decoy/` with scope parameter on `VaultFileStorage`.
3. Add second Room database file (e.g. `decoy.db`) or use `@Database` with separate instance — follow iOS `decoy.store` pattern.

---

### 2.2 Biometrics — BiometricPrompt vs LocalAuthentication

| Concern | iOS (`LocalAuthentication`) | Android (`BiometricPrompt` + `AndroidKeyStore`) | Migration impact |
|---------|----------------------------|--------------------------------------------------|------------------|
| Key storage | Keychain with `.biometryCurrentSet` ACL | `AndroidKeyStore` key with `setInvalidatedByBiometricEnrollment(true)` | **Parity achieved** — both invalidate on enrollment change. |
| Crypto integration | `LAContext` passed to Keychain via `kSecUseAuthenticationContext` | `BiometricPrompt.CryptoObject(cipher)` | **Parity achieved** — single prompt per unlock. |
| Prompt concurrency | Process-wide lock + 30s cooldown (`BiometricAuthenticationGate`) | No global cooldown; cancellation via `UserCanceledBiometricsException` | **Medium** — consider cooldown to prevent rapid retry abuse. |
| Decoy interaction | Biometric unlocks **primary only** | Same behavior expected | **Low** — preserve when adding decoy. |
| Fragment lifecycle | N/A (SwiftUI / coordinator) | `UnlockBiometricCipherPrompt` requires `Fragment` reference | **Medium** — prompt must be shown from resumed `Fragment`; handle rotation. |
| Weak vs strong biometrics | `deviceOwnerAuthenticationWithBiometrics` | `BIOMETRIC_WEAK` in `Extensions.kt` | **Low** — review whether `BIOMETRIC_STRONG` is required for vault apps on API 30+. |

**Key Android files:**

- `BiometricVaultProtectionHandler.kt` — KeyStore KEK wrap/unwrap
- `UnlockBiometricCipherPrompt.kt` — `androidx.biometric.BiometricPrompt`
- `UnlockFragment.kt` — unlock UI integration

**Android action items for biometrics:**

1. Audit `BIOMETRIC_WEAK` vs `BIOMETRIC_STRONG` for Play policy and security posture.
2. Add prompt cooldown parity with iOS (optional, 30s after cancel/failure).
3. Ensure decoy sessions disable biometric enablement UI (match iOS `SettingsView` behavior).

---

### 2.3 Intruder Alerts — CameraX vs AVFoundation

| Concern | iOS (`AVFoundation`) | Android (`CameraX`) | Migration impact |
|---------|---------------------|---------------------|------------------|
| API surface | `AVCaptureSession` + `AVCapturePhotoOutput` — manual session lifecycle | `ProcessCameraProvider` + `ImageCapture` — lifecycle-aware binding | Android is simpler but **tied to `LifecycleOwner`**. |
| Trigger context | Runs on main actor; dedicated short-lived session | Binds to unlock `Fragment` lifecycle | **High** — if fragment pauses mid-capture, photo is lost. |
| Warm-up | 600ms delay before capture | 300ms delay only | **Medium** — front camera may return black frame on some devices. |
| Timeout | 8s hard timeout | None | **Medium** — add coroutine `withTimeout`. |
| Permission model | Single `NSCameraUsageDescription`; requested when enabling intrusion alert | `CAMERA` runtime permission in `UnlockFragment` | **Low** — working; ensure permission rationale strings match iOS copy. |
| Background capture | Not supported (by design — only on failed unlock UI) | Same | N/A |
| Output format | JPEG via `AVCapturePhoto` | JPEG from `ImageProxy` planes | **Low** — verify compression quality parity. |

**Recommended Android intruder alert architecture:**

```
Failed password
    → IntrusionAlertService.recordFailedUnlockIfEnabled()
    → append index record immediately (no photo)
    → Application-scoped coroutine (not Fragment-scoped)
    → ProcessCameraProvider.get() with explicit unbind in finally
    → Optional: use ProcessLifecycleOwner.get() as fallback LifecycleOwner
    → withTimeout(8000) { captureFrontPhotoJPEG() }
    → update record with imageFileName
```

This decouples capture from Fragment destruction during unlock error handling.

---

## 3. Action Plan

Prioritized by user impact and technical dependency order.

### P0 — Critical (Ship Blockers for Parity)

| # | Task | Effort | Dependencies | Key files to create/modify |
|---|------|--------|--------------|---------------------------|
| 1 | **Implement Decoy Password** | Large (2–3 sprints) | — | `VaultProtectionType.kt`, `VaultService.kt`, new `VaultScope` enum, `VaultFileStorage.kt`, Room decoy DB, `DecoyPasswordSettingsScreen.kt`, `UnlockViewModel.kt` |
| 2 | **Disable Android Auto Backup for vault data** | Small (1 day) | — | `AndroidManifest.xml`, `res/xml/backup_rules.xml`, `res/xml/data_extraction_rules.xml` |

#### P0.1 Decoy Password — implementation checklist

Mirror iOS architecture exactly to minimize cross-platform drift:

1. Add `VaultProtectionType.DecoyPassword` and `VaultScope` (`Primary`, `Decoy`).
2. Extend `PasswordVaultProtectionHandler` to create/unlock decoy protection records (separate VMK).
3. Update `VaultService.unlock()` — try primary password, then decoy; return scope in session.
4. Scope-aware storage:
   - `filesDir/vault/` (primary)
   - `filesDir/vault-decoy/` (decoy)
5. Second Room database instance (`decoy.db`) or equivalent isolation.
6. `SessionRepository` holds active scope; gallery/settings observe scope.
7. Settings UI: set / change / remove decoy password; hide primary security controls in decoy session.
8. Validation: decoy password ≠ primary password.
9. Remove decoy: wipe decoy files + decoy DB (match `VaultService.reset(type: .decoyPassword)`).
10. Tests: `VaultLifecycleTest` + new `DecoyPasswordTest` mirroring iOS `testDecoyPasswordUsesSeparateScope`.

---

### P1 — High (Feature Quality & Security)

| # | Task | Effort | Notes |
|---|------|--------|-------|
| 3 | **Fix intrusion camera lifecycle** | Medium | Use application-scoped coroutine + `ProcessLifecycleOwner` fallback; add 8s timeout and 600ms warm-up. |
| 4 | **Add intrusion retention policy** | Small | 30-day age-out + orphan file cleanup on launch (port `IntrusionRetentionPolicy` from iOS). |
| 5 | **Localize intrusion alert note string** | Trivial | Replace hardcoded `"密码解锁失败"` with `R.string.intrusion_note_password_failed`. |
| 6 | **Remove stale decoy strings** | Small | Audit `values-*/strings.xml` onboarding copy until decoy ships. |
| 7 | **Biometric strength audit** | Small | Evaluate `BIOMETRIC_STRONG` requirement; document device compatibility impact. |

---

### P2 — Medium (Product Parity)

| # | Task | Effort | Notes |
|---|------|--------|-------|
| 8 | **Password recovery flow** | Large | Port `PasswordRecoveryService` — security Q&A wraps VMK with recovery KEK; add lockout policy. |
| 9 | **Premium / subscription gating** | Large | iOS uses RevenueCat; Android needs Play Billing + feature gates for decoy, intrusion, backup, emergency lock. |
| 10 | **Cross-platform backup test suite** | Medium | Automated round-trip: iOS export → Android restore and reverse. |
| 11 | **Decoy-aware backup policy** | Medium | Decide: primary-only backups (iOS behavior today) or optional decoy inclusion. |

---

### P3 — Low (Enhancements)

| # | Task | Effort | Notes |
|---|------|--------|-------|
| 12 | In-app camera capture to vault (CameraX) | Medium | iOS has `CameraCapturePicker`; Android import is gallery/SAF only. |
| 13 | Biometric prompt cooldown | Small | Match iOS 30s cooldown after cancel. |
| 14 | Intrusion alert on biometric failure | Small | Product decision — iOS also skips this today. |
| 15 | Share-target polish | Small | Android `ACTION_SEND` exists; improve parity with iOS App Group deferred import. |

---

## 4. Architecture Reference — Target State

After P0/P1 work, Android should match this iOS-aligned structure:

```
encryption/
  domain/
    VaultService.kt          ← unlock returns (VaultSession, VaultScope)
    models/
      VaultProtectionType.kt ← Password | Biometric | DecoyPassword
      VaultScope.kt          ← Primary | Decoy
    handlers/
      PasswordVaultProtectionHandler.kt
      BiometricVaultProtectionHandler.kt
io/
  VaultFileStorage.kt        ← scope-aware paths
security/
  IntrusionAlertService.kt   ← lifecycle-decoupled capture + retention
  IntrusionCameraCapture.kt
backup/
  domain/                    ← primary vault only (v5 unchanged)
settings/
  ui/compose/
    DecoyPasswordScreen.kt   ← new
    SecuritySettingsScreen.kt
```

---

## 5. Cross-Platform Compatibility Matrix

| Artifact | iOS → Android | Android → iOS | Notes |
|----------|---------------|---------------|-------|
| Encrypted `.crypt` files | ✅ | ✅ | Same AES-CBC v2 format |
| Backup V5 (`meta.json`) | ✅ | ✅ | Same schema; primary vault only |
| VMK wrapping params | ✅ | ✅ | PBKDF2-SHA256, 100k iterations |
| Decoy vault | ❌ | ❌ | Not portable until Android implements decoy |
| Intrusion alert index | ❌ | ❌ | Platform-local forensic log; no sync expected |
| Legacy Photok backups V1–V4 | ✅ | ✅ | Both retain migration paths |

---

## 6. Testing Checklist

Before declaring parity:

- [ ] Primary vault encrypt/decrypt round-trip (photo, video, thumbnail)
- [ ] Biometric enroll → unlock → enroll change invalidates old key
- [ ] Wrong password triggers intrusion record + front photo
- [ ] Intrusion retention: 101st record evicts oldest; 31-day record age-out
- [ ] Decoy password opens isolated vault; primary password opens primary
- [ ] Decoy password cannot equal primary password
- [ ] Decoy session hides change-password / biometric settings
- [ ] Remove decoy wipes decoy files and DB only
- [ ] iOS V5 backup restores on Android (photos, albums, metadata)
- [ ] Android V5 backup restores on iOS
- [ ] `adb backup` / Auto Backup does **not** include vault ciphertext
- [ ] SAF import of large video (>100 MB) succeeds on API 28–35

---

## 7. File Index — Quick Reference

### iOS (reference)

| Feature | Primary files |
|---------|---------------|
| Encryption | `Core/Crypto/CbcCryptoEngine.swift`, `VaultService.swift`, `VaultFileStorage.swift` |
| Intrusion | `Services/IntrusionAlertService.swift`, `Features/Settings/SecurityFeatureViews.swift` |
| Decoy | `VaultService.swift`, `VaultDataStore.swift`, `SecurityFeatureViews.swift` |
| Backup | `Services/BackupService.swift` |
| Biometrics | `VaultService.swift` (`BiometricVaultProtectionHandler`), `BiometricAuthenticationGate.swift` |

### Android (current)

| Feature | Primary files |
|---------|---------------|
| Encryption | `encryption/domain/crypto/CbcCryptoEngine.kt`, `VaultService.kt`, `io/VaultFileStorage.kt` |
| Intrusion | `security/IntrusionAlertService.kt`, `security/IntrusionCameraCapture.kt` |
| Decoy | — |
| Backup | `backup/domain/BackupStrategyImpl.kt`, `backup/domain/RestoreBackupV5.kt` |
| Biometrics | `encryption/domain/handlers/BiometricVaultProtectionHandler.kt`, `encryption/ui/UnlockBiometricCipherPrompt.kt` |

---

*This document should be updated when decoy password lands on Android and when backup/security manifest changes are merged.*
