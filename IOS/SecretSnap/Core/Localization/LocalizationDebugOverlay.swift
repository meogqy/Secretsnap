import SwiftUI

#if DEBUG

/// Top-of-screen banner when localization debug mode is active.
struct LocalizationDebugOverlay: View {
    @State private var missingCount = 0
    @State private var expanded = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "globe.badge.chevron.backward")
                    .foregroundStyle(.red)
                VStack(alignment: .leading, spacing: 2) {
                    Text("L10n Debug: \(LocalizationDebugMode.modeLabel)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                    if missingCount > 0 {
                        Text("\(missingCount) catalog keys missing for current locale")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }
                Spacer()
                Button(expanded ? "Hide" : "Scan") {
                    expanded.toggle()
                    if expanded {
                        let missing = LocalizationDebugMode.scanMissingKeys()
                        missingCount = missing.count
                        if !missing.isEmpty {
                            AppLogger.warning(
                                "L10nDebug missing keys (\(missing.count)):\n" + missing.prefix(40).joined(separator: "\n"),
                                category: .localization
                            )
                        }
                    }
                }
                .font(.caption.weight(.medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .overlay(alignment: .bottom) {
                Divider()
            }

            if expanded, missingCount > 0 {
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(LocalizationDebugMode.scanMissingKeys().prefix(30), id: \.self) { key in
                            Text("⚠️[\(key)]")
                                .font(.caption2.monospaced())
                                .foregroundStyle(.red)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                }
                .frame(maxHeight: 160)
                .background(Color.red.opacity(0.08))
            }
        }
    }
}

extension View {
    /// Pins the localization debug banner above content when debug mode is on.
    func localizationDebugOverlay() -> some View {
        overlay(alignment: .top) {
            if LocalizationDebugMode.isActive {
                LocalizationDebugOverlay()
                    .zIndex(999)
            }
        }
    }
}

/// SwiftUI `Text` that renders missing keys in red (for new screens).
struct L10nText: View {
    let key: String

    var body: some View {
        let raw = String(
            localized: String.LocalizationValue(key),
            bundle: LocalizationManager.appBundle
        )
        let display = LocalizationDebugMode.decorate(key: key, resolved: raw)
        if LocalizationDebugMode.isMissingKey(key: key, resolved: raw) {
            Text(display)
                .foregroundStyle(.red)
                .fontWeight(.semibold)
        } else {
            Text(display)
        }
    }
}

#endif
