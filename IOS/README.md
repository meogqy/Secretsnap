# SecretSnap iOS (English)

English-market build of SecretSnap — an encrypted private vault for photos, videos, and audio. SwiftUI native, aligned with Apple Human Interface Guidelines.

> **Note:** Future iOS updates for the English/international version should be made in this `ios_en/` directory, not `IOS/` (Chinese build).

## Tech Stack

| Component | Choice |
|-----------|--------|
| UI | SwiftUI + iOS 17+ |
| Persistence | SwiftData |
| Encryption | AES-256-CBC (PKCS7) + PBKDF2-HMAC-SHA256 |
| Biometrics | LocalAuthentication + Keychain |
| Photos | Photos / PhotosUI |
| Video | AVKit |
| Subscriptions | RevenueCat |

## Project Structure

```
ios_en/
├── SecretSnap.xcodeproj
├── project.yml
├── SecretSnap/
│   ├── App/
│   ├── Core/
│   ├── Services/Subscription/   # RevenueCat + feature gates
│   ├── Features/Subscription/   # Paywall + locked storefront
│   └── Resources/
│       └── Localizable.xcstrings  # All languages (en + zh-Hans + 9 skeletons)
└── SecretSnapShareExtension/
```

## Localization

Single global app — strings in `Localizable.xcstrings`, UI code uses `L10n.xxx`.

See [docs/localization/README.md](docs/localization/README.md) for supported locales and translation workflow.

## Development

### Requirements

- Xcode 15+ (Xcode 16+ recommended)
- iOS 17.0+ deployment target
- [xcodegen](https://github.com/yonaskolb/XcodeGen) (optional)

### Build

```bash
cd ios_en
xcodegen generate
open SecretSnap.xcodeproj
```

1. Select your **Development Team** in Signing & Capabilities
2. Enable App Group: `group.com.secretsnap.app` (main app + share extension)
3. **RevenueCat API keys** (not in source code):
   ```bash
   cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig
   # Edit Secrets.xcconfig — set REVENUECAT_TEST_API_KEY (Debug) and REVENUECAT_PRODUCTION_API_KEY (Release/TestFlight)
   ```
4. Run on simulator or device (⌘R)

### Clean rebuild (stale DerivedData / missing symbols)

If Xcode reports `member not found` (e.g. `refreshOnLocaleChange`) after adding Swift files:

```bash
cd IOS
./scripts/clean_build.sh
```

This runs `xcodegen generate`, verifies every `SecretSnap/**/*.swift` file is in `project.pbxproj`, clears DerivedData, resets SPM resolution, and performs a clean build.

**Indexing rule:** New Swift files under `SecretSnap/` are picked up automatically by `project.yml` (`sources: - path: SecretSnap`). Always run `xcodegen generate` after adding files outside Xcode — View extensions in `Core/Localization/LocaleRefreshCenter.swift` and similar are not registered until then.

See [docs/SWIFTDATA_CONCURRENCY.md](docs/SWIFTDATA_CONCURRENCY.md) for Swift 6 SwiftData strategy.

### Console noise

Some Xcode messages are **system-level warnings**, not app bugs. See [docs/KNOWN_CONSOLE_LOGS.md](docs/KNOWN_CONSOLE_LOGS.md) — notably `com.apple.CoreMotion.plist` / `Operation not permitted` from Emergency Lock’s CoreMotion usage (safe to ignore when the feature works on a physical device).

## Brand

- Primary colors: `#50C9C3` / `#006A66`
- **Display name:** SecretSnap
- Bundle ID: `com.secretsnap.app`
- Development region: `en`

## App Store

- `ITSAppUsesNonExemptEncryption = true` in Info.plist
- Positioning: offline privacy, encrypted local vault, subscription monetization
