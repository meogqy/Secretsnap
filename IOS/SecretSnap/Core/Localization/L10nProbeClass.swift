import Foundation

/// Marker type used by `LocalizationCoverageTests` to look up the host app bundle.
/// Lives in the main app target so `Bundle(for:)` returns the bundle that ships
/// `Localizable.xcstrings`.
final class L10nProbeClass {}