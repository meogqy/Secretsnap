import Foundation

#if DEBUG
import ObjectiveC
#endif

/// Debug-only localization diagnostics: missing-key highlighting and pseudolocalization.
///
/// Enable via Xcode scheme launch arguments (Edit Scheme → Run → Arguments):
///   `-L10nDebug`   — show unresolved keys as `⚠️[keyName]`
///   `-L10nPseudo`  — wrap every resolved string in `【~~~ text ~~~】` to expose layout overflow
///
/// Or set environment variable `L10N_DEBUG=1` / `L10N_PSEUDO=1`.
enum LocalizationDebugMode {

    enum Mode: String, Hashable {
        case off
        case missingKeys
        case pseudolocalize
    }

    static var mode: Mode = .off
    static var isActive: Bool = false
    private static let defaultsKey = "secretsnap.localizationDebugMode"

    static func bootstrap() {
        #if DEBUG
        if let saved = Mode(rawValue: UserDefaults.standard.string(forKey: defaultsKey) ?? "") {
            mode = saved
        }
        let args = ProcessInfo.processInfo.arguments
        let env = ProcessInfo.processInfo.environment
        if args.contains("-L10nDebug") || env["L10N_DEBUG"] == "1" {
            mode = .missingKeys
        } else if args.contains("-L10nPseudo") || env["L10N_PSEUDO"] == "1" {
            mode = .pseudolocalize
        }
        isActive = mode != .off
        if isActive {
            installBundleLookupHook()
        }
        #endif
    }

    #if DEBUG
    static var modeLabel: String {
        switch mode {
        case .off: return "Off"
        case .missingKeys: return "Missing keys"
        case .pseudolocalize: return "Pseudolocalize"
        }
    }
    #else
    static var modeLabel: String { "Off" }
    #endif

    static func resolve(
        _ key: String.LocalizationValue,
        bundle: Bundle,
        locale: Locale? = nil
    ) -> String {
        let keyString = String(describing: key)
        let resolved: String
        if let locale {
            resolved = String(
                localized: key,
                table: nil,
                bundle: bundle,
                locale: locale,
                comment: nil
            )
        } else {
            resolved = String(localized: key, bundle: bundle)
        }
        return decorate(key: keyString, resolved: resolved)
    }

    static func decorate(key: String, resolved: String) -> String {
        #if DEBUG
        guard isActive else { return resolved }
        switch mode {
        case .off:
            return resolved
        case .missingKeys:
            if isMissingKey(key: key, resolved: resolved) {
                return "⚠️[\(key)]"
            }
            return resolved
        case .pseudolocalize:
            return pseudolocalize(resolved)
        }
        #else
        return resolved
        #endif
    }

    #if DEBUG
    static func isMissingKey(key: String, resolved: String) -> Bool {
        let trimmed = resolved.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return true }
        if trimmed == key { return true }
        if trimmed.hasPrefix("⚠️[") { return true }
        return looksLikeCatalogKey(trimmed) && trimmed == key
    }

    /// Heuristic: catalog keys are lowerCamelCase without spaces.
    static func looksLikeCatalogKey(_ text: String) -> Bool {
        guard !text.contains(" "), text.count >= 4 else { return false }
        return text.first?.isLowercase == true
            && text.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) }
    }

    /// Expands copy ~40% to surface truncation in DE/FR-length locales.
    static func pseudolocalize(_ text: String) -> String {
        let padCount = max(2, text.count / 3)
        let pad = String(repeating: "~", count: padCount)
        return "【\(pad)\(text)\(pad)】"
    }

    /// Scan catalog keys for the active locale; returns keys that resolve to themselves.
    static func scanMissingKeys(
        locale: Locale = Locale.current,
        bundle: Bundle = LocalizationManager.appBundle
    ) -> [String] {
        guard let url = bundle.url(forResource: "Localizable", withExtension: "xcstrings"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let strings = json["strings"] as? [String: Any] else {
            return []
        }
        var missing: [String] = []
        for (key, rawEntry) in strings {
            guard rawEntry is [String: Any] else { continue }
            let runtime = String(
                localized: String.LocalizationValue(key),
                table: nil,
                bundle: bundle,
                locale: locale,
                comment: nil
            )
            if isMissingKey(key: key, resolved: runtime) {
                missing.append(key)
            }
        }
        return missing.sorted()
    }

    private static func installBundleLookupHook() {
        let bundleClass: AnyClass = Bundle.self
        let original = #selector(Bundle.localizedString(forKey:value:table:))
        let swizzled = #selector(Bundle.snap_debugLocalizedString(forKey:value:table:))
        guard let originalMethod = class_getInstanceMethod(bundleClass, original),
              let swizzledMethod = class_getInstanceMethod(bundleClass, swizzled) else {
            return
        }
        method_exchangeImplementations(originalMethod, swizzledMethod)
    }
    #endif
}

#if DEBUG
extension Bundle {
    @objc func snap_debugLocalizedString(
        forKey key: String,
        value: String?,
        table tableName: String?
    ) -> String {
        let resolved = snap_debugLocalizedString(forKey: key, value: value, table: tableName)
        return LocalizationDebugMode.decorate(key: key, resolved: resolved)
    }
}
#endif
