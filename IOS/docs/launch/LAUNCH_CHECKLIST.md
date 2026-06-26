# SecretSnap (ios_en) — Launch Checklist

Use this before submitting **v1.0.0** to the App Store.

## Status snapshot (as of pre-launch review)

| Area | Status | Blocker? |
|------|--------|----------|
| Core vault (encrypt / import / export) | Ready | — |
| Decoy password (Pro) | Ready | — |
| Password recovery (security Q) | Ready | — |
| RevenueCat integration (code) | Ready | **Key still `test_`** |
| Website (marketing + legal) | Source ready in `website/secretsnap/` — deploy to lubanlock.app | Redeploy needed |
| App Store listing copy | 41 locales in `docs/launch/`（全部已本地化） | Ready for ASC paste |
| iOS String Catalog (10 locales) | `Localizable.xcstrings` ~465–471/472 keys | Human review recommended |
| Android ja/ko/th/vi | `values-ja` … `values-vi` exported | Partial (~128 keys); expand mapping |
| Simulator functional tests | `scripts/run_simulator_tests.sh` | 10 tests passing (5 unit + 5 UI) |
| Screenshots | Not in repo | **Required for submission** |
| App Store Connect products | Not verified here | **Required** |
| Export compliance (encryption) | `ITSAppUsesNonExemptEncryption=true` | Answer in ASC |

---

## Phase 1 — Production payments (must do)

### 1. App Store Connect — In-App Purchases

Create subscriptions + lifetime in [App Store Connect](https://appstoreconnect.apple.com) for bundle `com.secretsnap.app`:

| Product ID (must match code) | Type |
|------------------------------|------|
| `com.secretsnap.app.premium.weekly` | Auto-renewable |
| `com.secretsnap.app.premium.monthly` | Auto-renewable |
| `com.secretsnap.app.premium.annual` | Auto-renewable (enable 7-day free trial if desired) |
| `com.secretsnap.app.premium.lifetime` | Non-consumable |

- Set pricing for your target regions (US + others).
- Add subscription group, localization (English), review screenshot for IAP if requested.
- Submit IAPs for review **with** the app binary.

### 2. RevenueCat — Production

1. [RevenueCat Dashboard](https://app.revenuecat.com) → Project → **Apps** → iOS app `com.secretsnap.app`.
2. Copy **Public API Key** (`appl_…`, not `test_…`).
3. Update `SecretSnap/Services/Subscription/SubscriptionConfig.swift`:
   ```swift
   static let revenueCatAPIKey = "appl_XXXXXXXXXXXX"
   ```
4. **Offerings**: ensure `default` offering maps weekly / monthly / annual / lifetime to ASC product IDs.
5. **Entitlement**: `SecretSnap Pro` (must match `SubscriptionProductID.entitlement`).
6. Disable or stop using Test Store for production builds.
7. Run on a **real device** with a **Sandbox Apple ID** — purchase, restore, expire, decoy Pro gate.

### 3. Version & build

- `project.yml`: `MARKETING_VERSION` (user-facing, e.g. `1.0.0`), bump `CURRENT_PROJECT_VERSION` per upload.
- Archive: Xcode → Product → Archive → Distribute → App Store Connect.
- Share Extension target must archive together (already embedded).

---

## Phase 2 — App Store Connect metadata

**入口索引：** [`ASO-LOCALE-INDEX.md`](./ASO-LOCALE-INDEX.md) — 41 个语言文件，命名格式 `{语言代码}-{中文名}.md`

| 用途 | 文件 |
|------|------|
| 英语（主要） | `en-US-英语美国.md` |
| 简体中文 | `zh-Hans-简体中文.md` |
| 审核备注 | `app-store-reviewer-notes-审核备注.md` |
| 全语言映射表 | `ASO-LOCALE-INDEX.md` |

Regenerate from YAML:

```bash
cd iOS
python3 scripts/write_secretsnap_aso_metadata.py   # 编辑文案后
python3 scripts/generate_aso_listings.py           # 生成 md 文件
```

> 全部 41 个语言均已母语本地化。如需更新文案，编辑 `scripts/write_secretsnap_aso_metadata.py` 或 `scripts/aso_locale_blocks_extra.py` 后重新生成。

- [ ] App name: **SecretSnap**
- [ ] Subtitle (30 chars)
- [ ] Description
- [ ] Keywords
- [ ] Promotional text (optional)
- [ ] Support URL: `https://secretsnap.lubanlock.app/support`
- [ ] Privacy Policy URL: `https://secretsnap.lubanlock.app/privacy`
- [ ] Marketing URL: `https://secretsnap.lubanlock.app` (features: `/features`)
- [ ] Category: **Photo & Video** (or Utilities)
- [ ] Age rating questionnaire (likely 4+; intrusion camera → answer honestly)
- [ ] **App Privacy** nutrition labels (no tracking; on-device data only)

### Export compliance

App uses AES (`ITSAppUsesNonExemptEncryption = true`):

- In App Store Connect: *Uses encryption* → Yes → typically **exempt** (standard HTTPS + on-device AES only) → attach self-classification if needed.

### Review notes for Apple

Include in “Notes for Review”:

- Test account is **not** applicable (no server login).
- How to unlock: set password on first launch.
- How to test Pro: Sandbox subscription or provide demo steps.
- Intrusion Alert uses front camera only on wrong password (optional feature).
- Decoy password opens separate vault (explain if reviewer asks).

---

## Phase 3 — Screenshots & preview (marketing assets)

Apple requires screenshots per device size. Minimum for iPhone:

| Device class | Size (portrait) | Priority |
|--------------|-----------------|----------|
| 6.7" (iPhone 15/16 Pro Max) | 1290 × 2796 | **Required** |
| 6.5" (older large) | 1284 × 2778 | Recommended |
| iPad Pro 12.9" | 2048 × 2732 | If iPad supported |

### Recommended 5–6 frames (story order)

1. **Hero** — Unlock screen + tagline: “Your private vault. On-device only.”
2. **Gallery** — Encrypted grid with import FAB.
3. **Security** — Intrusion alert / Face ID / Emergency lock (composite OK).
4. **Disguise** — Decoy password / fake vault (onboarding slide 3 or settings).
5. **Pro** — Paywall or “SecretSnap Pro” features list.
6. **Backup** — Encrypted ZIP backup (optional).

### How to produce

**Option A — Simulator captures (fastest)**  
1. Run iPhone 15 Pro Max simulator.  
2. `Cmd+S` save screenshots, add captions in Figma/Sketch.  
3. Use brand teal `#50C9C3` / `#006A66` frames.

**Option B — Real device**  
Better for camera / Face ID marketing shots.

**Option C — AI + device frame**  
Use `laozhang_gpt_image2_batch.py` for marketing backgrounds; overlay real UI screenshots.

Store masters in: `ios_en/docs/launch/screenshots/` (create when ready).

---

## Phase 4 — Website & legal

### Deploy updated site

Static files live in `website/secretsnap/`. Pages:

| URL | File |
|-----|------|
| `/` | `index.html` — marketing landing |
| `/features` | `features/index.html` |
| `/support` | `support/index.html` |
| `/privacy` | `privacy/index.html` |
| `/terms` | `terms/index.html` |

After deploy, add screenshots to `assets/screenshots/` and update `index.html` placeholders.

- [ ] Redeploy to server (`139.180.136.197` or your host)
- [ ] Verify all routes return 200
- [ ] Replace homepage screenshot placeholders when captures are ready
- [ ] Swap App Store badge link when app is approved

### Ops

- [ ] `contact.app` mailbox forwards to a real inbox.
- [ ] Terms / Privacy include decoy vault, password recovery, intrusion camera (done in source).
- [ ] Refund policy: Apple handles IAP refunds; documented in Terms.

---

## Simulator functional tests (automated)

```bash
cd ios_en
./scripts/run_simulator_tests.sh
```

**Coverage (10 tests, iPhone 17 Pro Max simulator):**

| Suite | Tests |
|-------|-------|
| `VaultFunctionalTests` | Create/unlock vault, decoy scope, wrong password |
| `SubscriptionIntegrationTests` | Config valid (live RC skipped unless `RUN_REVENUECAT_INTEGRATION=1`) |
| `FunctionalUITests` | Onboarding → setup → main; unlock relaunch; premium mock; settings tab; wrong password error |

UITest launch flags: `-UITesting`, `-UITestResetState`, `-UITestFastPaywall`, `-UITestPremium`.

---

## Phase 5 — Post-submit

- [ ] Monitor RevenueCat dashboard + App Store Connect sales.
- [ ] Plan **1.0.1** for crash fixes from TestFlight external testers (optional but recommended).
- [ ] **ios_cn** / **Android Play** are separate releases (Android billing not wired to RevenueCat in this repo yet).

---

## Quick “can we ship today?”

**No** — switch RevenueCat to `appl_` + create ASC IAPs + upload screenshots + Sandbox purchase test.

**Yes, after** ~1–2 days of store setup + screenshot pass + one Sandbox end-to-end test.

---

## Phase 6 — App Store Connect Submission (App Review "Unable to Add for Review" blockers)

App Store Connect shows **6 mandatory fields** before "Add for Review" is enabled. Each is solved by the content below; full copy/paste values live in [`SUBMISSION_CHECKLIST.md`](./SUBMISSION_CHECKLIST.md).

| # | Blocker | Resolution |
|---|---------|------------|
| 1 | Upload screenshots for 6.9-inch iPhone displays | `./scripts/capture_appstore_screenshots.sh` (outputs `iOS/aso_appstore/6.9/<lang>/*.png` at 1320×2868) |
| 2 | Set up Content Rights in App Information | Select "No" for third-party content |
| 3 | Select a primary category | **Photo & Video** (primary), **Utilities** (secondary) |
| 4 | Respond to age ratings questions | All "No" → expected rating **4+** |
| 5 | Admin must provide privacy practices | App Privacy: Purchases / User Content / Identifiers — App Functionality, not linked, not tracked |
| 6 | (Implicit) Upload build | Xcode → Product → Archive → Distribute App → App Store Connect |

### Pre-submit verification

```bash
# 1. Confirm RevenueCat API key is set
cat /Users/qigangye/projects/Secretsnap/iOS/Config/Secrets.xcconfig
# Must contain: REVENUECAT_PRODUCTION_API_KEY = appl_...

# 2. Confirm Info.plist is well-formed
/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" \
  /Users/qigangye/projects/Secretsnap/iOS/SecretSnap/Resources/Info.plist
/usr/libexec/PlistBuddy -c "Print :RevenueCatAPIKey" \
  /Users/qigangye/projects/Secretsnap/iOS/SecretSnap/Resources/Info.plist

# 3. Confirm In-App Purchase capability is enabled
# https://developer.apple.com/account/resources/identifiers/list
# → com.secretsnap.app → Capabilities → In-App Purchase ✅

# 4. Confirm Paid Applications Agreement is signed
# https://appstoreconnect.apple.com → Agreements, Tax, and Banking
# → Paid Applications Agreement: Active

# 5. Capture 6.5" screenshots
cd /Users/qigangye/projects/Secretsnap/iOS
./scripts/capture_appstore_screenshots.sh --all-langs

# 6. Clean build + archive in Xcode
./scripts/clean_build.sh
open SecretSnap.xcodeproj
# Product → Archive → Distribute App → App Store Connect → Upload
```

### Known config gotchas (RevenueCat "Offerings are empty" history)

These were all debugged during v1.0 prep. Do NOT re-introduce them:

- ✅ Each Offering package must attach **exactly one** App Store product (no Test Store products in production offerings)
- ✅ API key prefix `appl_` → production build; `test_` only when explicitly testing StoreKit sandbox
- ✅ Entitlement identifier must match code (`SubscriptionProductID.entitlement = "Secret Snap Pro"`)
- ✅ App Store Connect IAPs must have **pricing set** before StoreKit returns them
- ✅ Paid Applications Agreement must be **Active** (not Pending)
- ✅ Apple Developer → Capabilities → **In-App Purchase** must be enabled for `com.secretsnap.app`
