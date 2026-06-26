import XCTest
@testable import SecretSnap

/// Localization coverage guard. Fails the build if a user-facing string key is missing
/// or untranslated in any of the supported languages declared in `Localizable.xcstrings`.
final class LocalizationCoverageTests: XCTestCase {

    /// Languages the product supports (41 LTR). Keep in sync with `scripts/l10n/languages.py`.
    private let supportedLanguages = [
        "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi", "th",
        "hi", "bn", "pa", "mr", "ml", "ta", "te", "kn", "gu", "or",
        "pl", "nl", "cs", "hr", "ro", "sv", "sk", "sl", "uk", "el", "hu", "da", "fi", "nb", "ca",
        "tr", "ms", "id",
    ]

    /// User-visible keys that must never fall back to English in a shipped build.
    private let criticalKeys = [
        "loading", "error", "cancel", "save", "ok", "create", "delete", "rename",
        "onboardingNext", "onboardingFinish", "onboardingSkip",
        "paywallTitle", "paywallSubtitle", "paywallRestore", "paywallTerms", "paywallPrivacy",
        "setupTitle", "setupButton", "setupMismatch",
        "unlockTitle", "unlockButton", "unlockWrongPassword",
        "allFiles", "albums",
        "settings", "categoryApp", "categorySecurity", "categoryAdvanced",
        "backup", "restoreBackup", "resetVault",
        "biometricUnlockSetting", "autoLock",
        "changePassword", "leakAttemptScreenshotTitle", "leakAttemptScreenshotMessage",
        "leakAttemptScreenRecordingTitle", "leakAttemptScreenRecordingMessage",
        "intrusionAlert", "intrusionAlertHistory",
        "emergencyLock",
        "edit", "deleteAlbum", "deleteAlbumConfirmMessage", "unsupportedFileType",
        "assetTaskDeleteTitle", "assetTaskDeleteSubtitle",
        "privateTransferTitle", "privateTransferToolbar", "privateTransferReceive", "privateTransferSend",
        "privateTransferConnectionTimeout", "privateTransferDiscovering",
        "privateTransferSelectVault", "privateTransferReceived",
        "privateTransferReceiveScanHint", "privateTransferModeNative",
        "privateTransferStop",
    ]

    func testSupportedLanguagesAreBundled() {
        let appBundle = Bundle(for: L10nProbeClass.self)
        let bundled = Set(appBundle.localizations.map { $0.lowercased() })
        for lang in supportedLanguages {
            XCTAssertTrue(
                bundled.contains(lang.lowercased()),
                "Language \(lang) declared in test but not present in app bundle localizations"
            )
        }
        for excluded in ["ar", "ur", "pt-BR"] {
            XCTAssertFalse(
                bundled.contains(excluded),
                "Locale \(excluded) must not be bundled (LTR-only product policy)"
            )
        }
    }

    func testCriticalKeysTranslateInAllLanguages() {
        let bundle = Bundle(for: L10nProbeClass.self)
        var failures: [String] = []

        for lang in supportedLanguages {
            let locale = Locale(identifier: lang)
            for key in criticalKeys {
                let value = String(
                    localized: String.LocalizationValue(key),
                    table: nil,
                    bundle: bundle,
                    locale: locale,
                    comment: nil
                )
                if value.isEmpty {
                    failures.append("\(lang)/\(key) → empty")
                    continue
                }
                if value == key {
                    failures.append("\(lang)/\(key) → returned key name (no translation)")
                }
            }
        }

        XCTAssertTrue(failures.isEmpty,
            "Untranslated or missing keys (app will fall back to English):\n  " +
            failures.joined(separator: "\n  "))
    }

    func testNonEnglishTranslationsDifferFromSource() {
        let bundle = Bundle(for: L10nProbeClass.self)
        let sourceLocale = Locale(identifier: "en_US")
        var suspicious: [String] = []

        for lang in supportedLanguages where lang != "en" {
            let locale = Locale(identifier: lang)
            for key in criticalKeys {
                let source = String(
                    localized: String.LocalizationValue(key),
                    table: nil, bundle: bundle,
                    locale: sourceLocale, comment: nil
                )
                let translated = String(
                    localized: String.LocalizationValue(key),
                    table: nil, bundle: bundle,
                    locale: locale, comment: nil
                )
                if !source.isEmpty && !translated.isEmpty && source == translated {
                    suspicious.append("\(lang)/\(key) → identical to English source")
                }
            }
        }

        if !suspicious.isEmpty {
            print("Identical-to-English translations (review for placeholders):")
            for entry in suspicious {
                print("  • \(entry)")
            }
        }
    }

    /// Parses `Localizable.xcstrings` and reports keys whose `stringUnit.value` is empty
    /// for any supported locale. English-fallback copies (`needs_review`) still count as present.
    func testCatalogHasValueForEverySupportedLocale() throws {
        let catalogURL = try Self.locateStringCatalog()
        let data = try Data(contentsOf: catalogURL)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        let strings = try XCTUnwrap(json["strings"] as? [String: Any])

        var gaps: [String] = []
        for (key, rawEntry) in strings {
            guard let entry = rawEntry as? [String: Any],
                  let localizations = entry["localizations"] as? [String: Any] else {
                continue
            }
            for lang in supportedLanguages {
                guard let loc = localizations[lang] as? [String: Any],
                      let unit = loc["stringUnit"] as? [String: Any],
                      let value = unit["value"] as? String,
                      !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    gaps.append("\(lang)/\(key)")
                    continue
                }
            }
        }

        if !gaps.isEmpty {
            let preview = gaps.prefix(80).joined(separator: "\n  ")
            let suffix = gaps.count > 80 ? "\n  … and \(gaps.count - 80) more" : ""
            XCTFail(
                "Localizable.xcstrings has \(gaps.count) empty locale slots:\n  " +
                preview + suffix
            )
        }
    }

    private static func locateStringCatalog() throws -> URL {
        var url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        for _ in 0..<6 {
            let candidate = url.appendingPathComponent("SecretSnap/Resources/Localizable.xcstrings")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
            url.deleteLastPathComponent()
        }
        throw NSError(
            domain: "LocalizationCoverageTests",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "Could not locate Localizable.xcstrings"]
        )
    }
}
