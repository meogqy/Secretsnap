import XCTest

/// Persists XCUITest screenshots as `<step_id>.png` under `outputRoot()/<locale>/`
/// (same layout as ASO-Factory `output/<app>/<locale>/01_onboarding_01.png`).
enum LocalizationScreenshotStore {

    /// Override with env `L10N_SCREENSHOT_DIR` (absolute path).
    static func outputRoot() -> URL {
        if let custom = ProcessInfo.processInfo.environment["L10N_SCREENSHOT_DIR"],
           !custom.isEmpty {
            return URL(fileURLWithPath: custom, isDirectory: true)
        }
        var url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        for _ in 0..<8 {
            let candidate = url.appendingPathComponent(
                "DerivedData/Regression/L10nScreenshots",
                isDirectory: true
            )
            if FileManager.default.fileExists(atPath: url.appendingPathComponent("SecretSnap").path)
                || FileManager.default.fileExists(atPath: candidate.deletingLastPathComponent().path) {
                return candidate
            }
            url.deleteLastPathComponent()
        }
        return URL(fileURLWithPath: "/tmp/L10nScreenshots", isDirectory: true)
    }

    /// Saves `<pageName>.png` under `outputRoot()/locale/` (pageName is usually a step id like `01_onboarding_01`).
    @discardableResult
    static func capture(
        app: XCUIApplication,
        locale: String,
        pageName: String,
        file: StaticString = #file,
        line: UInt = #line
    ) -> URL {
        let safePage = pageName
            .replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "-")
        let dir = outputRoot().appendingPathComponent(locale, isDirectory: true)
        let fileURL = dir.appendingPathComponent("\(safePage).png")

        let shot = app.screenshot()
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try shot.pngRepresentation.write(to: fileURL)
        } catch {
            XCTFail("Screenshot write failed \(fileURL.path): \(error)", file: file, line: line)
        }
        return fileURL
    }

    static func allScreenshots(for locale: String) -> [URL] {
        let dir = outputRoot().appendingPathComponent(locale, isDirectory: true)
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: nil
        ) else { return [] }
        return urls.filter { $0.pathExtension.lowercased() == "png" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    /// Must match `LocalizationCoverageTests.supportedLanguages` (41 LTR locales).
    static let supportedLocales = [
        "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi", "th",
        "hi", "bn", "pa", "mr", "ml", "ta", "te", "kn", "gu", "or",
        "pl", "nl", "cs", "hr", "ro", "sv", "sk", "sl", "uk", "el", "hu", "da", "fi", "nb", "ca",
        "tr", "ms", "id",
    ]

    /// Subset via env `L10N_SCREENSHOT_LOCALES=de,ja,zh-Hans` (comma-separated).
    static func localesToRun() -> [String] {
        guard let raw = ProcessInfo.processInfo.environment["L10N_SCREENSHOT_LOCALES"],
              !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return supportedLocales
        }
        return raw
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
