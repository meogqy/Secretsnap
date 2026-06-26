import UIKit
import Vision
import XCTest

/// OCR + script heuristics to sanity-check localized screenshots.
enum LocalizationLanguageVision {

    struct ValidationResult {
        let locale: String
        let file: URL
        let recognizedText: String
        let passed: Bool
        let detail: String
    }

    /// Run Vision OCR on a PNG and assert the text contains script markers for `locale`.
    static func validateScreenshot(
        at url: URL,
        locale: String,
        file: StaticString = #file,
        line: UInt = #line
    ) -> ValidationResult {
        guard let data = try? Data(contentsOf: url),
              let image = UIImage(data: data),
              let cgImage = image.cgImage else {
            let result = ValidationResult(
                locale: locale,
                file: url,
                recognizedText: "",
                passed: false,
                detail: "Could not load image"
            )
            XCTFail("Vision: unreadable image \(url.lastPathComponent)", file: file, line: line)
            return result
        }

        let text = recognizeText(in: cgImage, localeHint: locale)
        let (passed, detail) = matchesLocaleScript(text, locale: locale)
        let result = ValidationResult(
            locale: locale,
            file: url,
            recognizedText: text,
            passed: passed,
            detail: detail
        )
        if !passed {
            XCTFail(
                "[\(locale)] \(url.lastPathComponent): \(detail). OCR snippet: \(text.prefix(120))",
                file: file,
                line: line
            )
        }
        return result
    }

    // MARK: - OCR

    private static func recognizeText(in cgImage: CGImage, localeHint: String) -> String {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = visionLanguages(for: localeHint)

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])

        let lines = (request.results ?? [])
            .compactMap { $0.topCandidates(1).first?.string }
        return lines.joined(separator: "\n")
    }

    private static func visionLanguages(for locale: String) -> [String] {
        switch locale {
        case "zh-Hans": return ["zh-Hans", "zh-Hant", "en-US"]
        case "zh-Hant": return ["zh-Hant", "zh-Hans", "en-US"]
        case "ja": return ["ja-JP", "en-US"]
        case "ko": return ["ko-KR", "en-US"]
        case "de": return ["de-DE", "en-US"]
        case "fr": return ["fr-FR", "en-US"]
        case "es": return ["es-ES", "en-US"]
        case "pt": return ["pt-BR", "pt-PT", "en-US"]
        case "it": return ["it-IT", "en-US"]
        case "ru": return ["ru-RU", "en-US"]
        case "vi": return ["vi-VN", "en-US"]
        default: return ["en-US"]
        }
    }

    // MARK: - Script heuristics

    /// Returns (passed, detail). Intentionally lightweight — catches wrong-locale / Raw Key regressions.
    private static func matchesLocaleScript(_ text: String, locale: String) -> (Bool, String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return (false, "OCR returned no text")
        }

        // Raw catalog keys should never dominate a shipped screen.
        if trimmed.contains("paywallTitle") || trimmed.contains("onboardingSlide") {
            return (false, "Raw localization key visible")
        }

        switch locale {
        case "en":
            let hasLatin = trimmed.unicodeScalars.contains { CharacterSet.alphanumerics.contains($0) }
            return (hasLatin, hasLatin ? "Latin script present" : "Expected Latin letters")

        case "zh-Hans", "zh-Hant":
            let hasCJK = trimmed.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
            return (hasCJK, hasCJK ? "CJK ideographs present" : "Expected Chinese characters")

        case "ja":
            let hasKana = trimmed.unicodeScalars.contains { scalar in
                (0x3040...0x309F).contains(scalar.value)  // Hiragana
                    || (0x30A0...0x30FF).contains(scalar.value) // Katakana
            }
            let hasCJK = trimmed.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
            return (hasKana || hasCJK, hasKana ? "Japanese kana present" : "Expected hiragana/katakana")

        case "ko":
            let hasHangul = trimmed.unicodeScalars.contains { (0xAC00...0xD7AF).contains($0.value) }
            return (hasHangul, hasHangul ? "Hangul syllables present" : "Expected Korean hangul")

        case "ru":
            let hasCyrillic = trimmed.unicodeScalars.contains { (0x0400...0x04FF).contains($0.value) }
            return (hasCyrillic, hasCyrillic ? "Cyrillic present" : "Expected Cyrillic letters")

        case "vi":
            let vietnameseMarks: Set<UnicodeScalar> = [
                "ă", "â", "đ", "ê", "ô", "ơ", "ư",
                "Ă", "Â", "Đ", "Ê", "Ô", "Ơ", "Ư",
            ].compactMap { UnicodeScalar(String($0)) }.reduce(into: Set()) { $0.insert($1) }
            let hasMark = trimmed.unicodeScalars.contains { vietnameseMarks.contains($0) }
            return (hasMark, hasMark ? "Vietnamese diacritics present" : "Expected Vietnamese tone marks")

        case "de":
            let marks: Set<UnicodeScalar> = ["ä", "ö", "ü", "ß", "Ä", "Ö", "Ü"]
                .compactMap { UnicodeScalar(String($0)) }.reduce(into: Set()) { $0.insert($1) }
            // German UI may be all-ASCII on short screens; accept Latin + optional umlauts.
            let hasLatin = trimmed.unicodeScalars.contains { CharacterSet.letters.contains($0) }
            let hasUmlaut = trimmed.unicodeScalars.contains { marks.contains($0) }
            return (hasLatin, hasUmlaut ? "German umlauts present" : "Latin script present (DE)")

        case "fr", "es", "pt", "it":
            let accented = trimmed.unicodeScalars.contains { scalar in
                CharacterSet.letters.contains(scalar) && scalar.value > 127
            }
            let hasLatin = trimmed.unicodeScalars.contains { CharacterSet.letters.contains($0) }
            return (hasLatin, accented ? "Accented Latin present" : "Latin script present (\(locale))")

        default:
            return (true, "No heuristic for \(locale)")
        }
    }
}
