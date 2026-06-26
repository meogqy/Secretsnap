import XCTest
@testable import SecretSnap

/// Validates pseudolocalization transforms and catalog completeness helpers
/// used by the Simulator manual smoke checklist.
final class LocalizationPseudolocalizationTests: XCTestCase {

    private let supportedLanguages = [
        "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi",
    ]

    func testPseudolocalizeExpandsShortStrings() {
        #if DEBUG
        let input = "Save"
        let output = LocalizationDebugMode.pseudolocalize(input)
        XCTAssertTrue(output.hasPrefix("【"))
        XCTAssertTrue(output.hasSuffix("】"))
        XCTAssertGreaterThan(output.count, input.count + 4)
        #endif
    }

    func testMissingKeyHeuristicDetectsRawCatalogKeys() {
        #if DEBUG
        XCTAssertTrue(LocalizationDebugMode.isMissingKey(key: "paywallTitle", resolved: "paywallTitle"))
        XCTAssertFalse(LocalizationDebugMode.isMissingKey(key: "paywallTitle", resolved: "Unlock Premium"))
        XCTAssertTrue(LocalizationDebugMode.looksLikeCatalogKey("assetTaskDeleteTitle"))
        XCTAssertFalse(LocalizationDebugMode.looksLikeCatalogKey("Export complete"))
        #endif
    }

    func testCatalogScanFindsNoEmptyEnglishValues() throws {
        let catalogURL = try locateStringCatalog()
        let data = try Data(contentsOf: catalogURL)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        let strings = try XCTUnwrap(json["strings"] as? [String: Any])

        var emptyEnglish: [String] = []
        for (key, rawEntry) in strings {
            guard let entry = rawEntry as? [String: Any],
                  let locs = entry["localizations"] as? [String: Any],
                  let en = locs["en"] as? [String: Any],
                  let unit = en["stringUnit"] as? [String: Any],
                  let value = unit["value"] as? String,
                  !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                emptyEnglish.append(key)
                continue
            }
        }
        XCTAssertTrue(
            emptyEnglish.isEmpty,
            "Keys with empty English source: \(emptyEnglish.prefix(20).joined(separator: ", "))"
        )
    }

    func testPseudolocalizationLengthStressSample() throws {
        let catalogURL = try locateStringCatalog()
        let data = try Data(contentsOf: catalogURL)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        let strings = try XCTUnwrap(json["strings"] as? [String: Any])

        let sampleKeys = ["settings", "paywallTitle", "deleteAlbumConfirmMessage", "exporting"]
        #if DEBUG
        for key in sampleKeys {
            guard let entry = strings[key] as? [String: Any],
                  let locs = entry["localizations"] as? [String: Any],
                  let en = locs["en"] as? [String: Any],
                  let unit = en["stringUnit"] as? [String: Any],
                  let value = unit["value"] as? String else {
                continue
            }
            let pseudo = LocalizationDebugMode.pseudolocalize(value)
            XCTAssertGreaterThan(
                pseudo.count,
                value.count,
                "Pseudolocalization should lengthen \(key)"
            )
        }
        #endif
    }

    private func locateStringCatalog() throws -> URL {
        var url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        for _ in 0..<6 {
            let candidate = url.appendingPathComponent("SecretSnap/Resources/Localizable.xcstrings")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
            url.deleteLastPathComponent()
        }
        throw NSError(domain: "LocalizationPseudolocalizationTests", code: 1)
    }
}
