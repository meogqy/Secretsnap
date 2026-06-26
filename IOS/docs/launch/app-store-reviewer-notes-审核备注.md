# App Store Reviewer Notes (English — paste into App Store Connect → App Review)

This app stores all user media encrypted locally. No login or backend account.

1. Complete onboarding → set a vault password.
2. Gallery → tap capture (+) → Photo, Video, or Audio (requires SecretSnap Pro; use Sandbox Apple ID).
3. Settings → Security: Intrusion Alert, Decoy Password, Password Recovery.
4. Subscription paywall: test Weekly / Monthly / Annual / Lifetime with Sandbox.

Intrusion Alert may capture a front-camera photo after repeated wrong passwords when enabled.
Decoy password opens a separate vault scope; Face ID / Touch ID unlocks the primary vault.
Media is captured in-app only — the app does not bulk-import from the system Photos library.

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
| Marketing URL | https://secretsnap.lubanlock.app/ |
| Support URL | https://secretsnap.lubanlock.app/support |
| Privacy Policy | https://secretsnap.lubanlock.app/privacy |
| Terms of Service | https://secretsnap.lubanlock.app/terms |
