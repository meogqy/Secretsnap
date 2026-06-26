import Foundation

enum AppThemeMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return L10n.themeSystem
        case .light: return L10n.themeLight
        case .dark: return L10n.themeDark
        }
    }
}

enum StartPage: String, CaseIterable, Identifiable {
    case allFiles
    case albums

    var id: String { rawValue }

    var label: String {
        switch self {
        case .allFiles: return L10n.allFiles
        case .albums: return L10n.albums
        }
    }
}

enum LockTimeout: Int, CaseIterable, Identifiable {
    case immediately = 0
    case oneMinute = 60_000
    case twoMinutes = 120_000
    case fiveMinutes = 300_000
    case tenMinutes = 600_000
    case never = -1

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .immediately: return L10n.timeoutImmediately
        case .oneMinute: return L10n.timeoutOneMinute
        case .twoMinutes: return L10n.timeoutTwoMinutes
        case .fiveMinutes: return L10n.timeoutFiveMinutes
        case .tenMinutes: return L10n.timeoutTenMinutes
        case .never: return L10n.timeoutNever
        }
    }
}

@MainActor
final class AppConfig: ObservableObject {
    static let shared = AppConfig()

    private let defaults = UserDefaults.standard
    static let appGroupID = "group.com.secretsnap.app"

    /// User-visible version from `MARKETING_VERSION` / App Store Connect.
    /// Update only in Xcode / `project.pbxproj` before release.
    nonisolated static var marketingVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }

    /// Bump when shipping a new What's New sheet. Independent of hotfix `marketingVersion`
    /// bumps (e.g. 1.2.1) so the sheet is not re-shown without new content.
    static let latestFeatureReleaseID = "1.2.0"

    @Published var systemFirstStart: Bool {
        didSet { defaults.set(systemFirstStart, forKey: Keys.systemFirstStart) }
    }
    @Published var systemDesign: AppThemeMode {
        didSet { defaults.set(systemDesign.rawValue, forKey: Keys.systemDesign) }
    }
    @Published var galleryStartPage: StartPage {
        didSet { defaults.set(galleryStartPage.rawValue, forKey: Keys.galleryStartPage) }
    }
    @Published var securityLockTimeout: LockTimeout {
        didSet { defaults.set(securityLockTimeout.rawValue, forKey: Keys.lockTimeout) }
    }
    @Published var biometricAuthenticationEnabled: Bool {
        didSet { defaults.set(biometricAuthenticationEnabled, forKey: Keys.biometricEnabled) }
    }
    @Published var securityEmergencyLockEnabled: Bool {
        didSet { defaults.set(securityEmergencyLockEnabled, forKey: Keys.emergencyLockEnabled) }
    }
    @Published var securityIntrusionAlertEnabled: Bool {
        didSet { defaults.set(securityIntrusionAlertEnabled, forKey: Keys.intrusionAlertEnabled) }
    }
    @Published var imageViewerLoopVideos: Bool {
        didSet { defaults.set(imageViewerLoopVideos, forKey: Keys.loopVideos) }
    }
    @Published var imageViewerMuteVideoPlayer: Bool {
        didSet { defaults.set(imageViewerMuteVideoPlayer, forKey: Keys.muteVideos) }
    }
    @Published var imageViewerPlaybackSpeed: Float {
        didSet { defaults.set(imageViewerPlaybackSpeed, forKey: Keys.playbackSpeed) }
    }
    @Published var lastShownFeatureVersion: String {
        didSet { defaults.set(lastShownFeatureVersion, forKey: Keys.lastFeatureVersion) }
    }
    /// BCP-47 tag; empty string = follow system.
    @Published var appLanguage: String {
        didSet { defaults.set(appLanguage, forKey: Keys.appLanguage) }
    }
    /// Default validity (days) for in-app camera / audio captures. `0` = permanent; otherwise clamped to 1…720.
    @Published var captureValidityDays: Int {
        didSet {
            let clamped = Self.clampCaptureValidityDays(captureValidityDays)
            if clamped != captureValidityDays {
                captureValidityDays = clamped
                return
            }
            defaults.set(captureValidityDays, forKey: Keys.captureValidityDays)
        }
    }

    var justFinishedSetup = false
    private(set) var backgroundTimestamp: Date?

    private enum Keys {
        static let systemFirstStart = "system^firstStart"
        static let systemDesign = "system^design"
        static let galleryStartPage = "gallery^startPage"
        static let lockTimeout = "security^lockTimeout"
        static let biometricEnabled = "security^biometricAuthenticationEnabled"
        static let emergencyLockEnabled = "security^emergencyLockEnabled"
        static let intrusionAlertEnabled = "security^intrusionAlertEnabled"
        static let loopVideos = "imageViewer^loopVideo"
        static let muteVideos = "imageViewer^muteVideoPlayer"
        static let playbackSpeed = "imageViewer^playbackSpeed"
        static let gallerySortField = "sort^galleryField"
        static let gallerySortOrder = "sort^galleryOrder"
        static let albumSortField = "sort^albumField"
        static let albumSortOrder = "sort^albumOrder"
        static let lastFeatureVersion = "system^lastFeatureVersion"
        static let appLanguage = "system^appLanguage"
        static let captureValidityDays = "security^captureValidityDays"
    }

    nonisolated static let maxCaptureValidityDays = 720
    nonisolated static let minCaptureValidityDays = 1
    /// Sentinel: content never auto-expires (`expiresAt` is nil).
    nonisolated static let permanentCaptureValidityDays = 0
    nonisolated static let defaultCaptureValidityDays = 7

    nonisolated static func isPermanentCaptureValidity(_ days: Int) -> Bool {
        days == permanentCaptureValidityDays
    }

    nonisolated static func clampCaptureValidityDays(_ days: Int) -> Int {
        if isPermanentCaptureValidity(days) { return permanentCaptureValidityDays }
        return min(max(days, minCaptureValidityDays), maxCaptureValidityDays)
    }

    /// Expiry timestamp (ms) from import time and validity window; `nil` when permanent.
    nonisolated static func expiresAt(importedAtMs: TimeInterval, validityDays: Int) -> TimeInterval? {
        let clamped = clampCaptureValidityDays(validityDays)
        guard !isPermanentCaptureValidity(clamped) else { return nil }
        return importedAtMs + Double(clamped) * 86_400_000
    }

    private init() {
        systemFirstStart = defaults.object(forKey: Keys.systemFirstStart) as? Bool ?? true
        systemDesign = AppThemeMode(rawValue: defaults.string(forKey: Keys.systemDesign) ?? "") ?? .system
        galleryStartPage = StartPage(rawValue: defaults.string(forKey: Keys.galleryStartPage) ?? "") ?? .allFiles
        let timeoutRaw = defaults.integer(forKey: Keys.lockTimeout)
        securityLockTimeout = LockTimeout(rawValue: timeoutRaw == 0 && defaults.object(forKey: Keys.lockTimeout) == nil ? 300_000 : timeoutRaw) ?? .fiveMinutes
        biometricAuthenticationEnabled = defaults.bool(forKey: Keys.biometricEnabled)
        securityEmergencyLockEnabled = defaults.bool(forKey: Keys.emergencyLockEnabled)
        securityIntrusionAlertEnabled = defaults.bool(forKey: Keys.intrusionAlertEnabled)
        imageViewerLoopVideos = defaults.bool(forKey: Keys.loopVideos)
        imageViewerMuteVideoPlayer = defaults.bool(forKey: Keys.muteVideos)
        imageViewerPlaybackSpeed = defaults.object(forKey: Keys.playbackSpeed) as? Float ?? 1.0
        lastShownFeatureVersion = defaults.string(forKey: Keys.lastFeatureVersion) ?? ""
        appLanguage = defaults.string(forKey: Keys.appLanguage) ?? ""
        let storedDays = defaults.object(forKey: Keys.captureValidityDays) as? Int
        captureValidityDays = Self.clampCaptureValidityDays(storedDays ?? Self.defaultCaptureValidityDays)
    }

    func gallerySort() -> SortPreference {
        Self.readGallerySort(from: defaults)
    }

    func setGallerySort(_ sort: SortPreference) {
        Self.writeGallerySort(sort, to: defaults)
    }

    func albumSort() -> SortPreference {
        Self.readAlbumSort(from: defaults)
    }

    func setAlbumSort(_ sort: SortPreference) {
        Self.writeAlbumSort(sort, to: defaults)
    }

    /// UserDefaults-backed sort reads are safe from any isolation domain
    /// (e.g. `@State` property wrappers during `View` initialization).
    nonisolated static func readGallerySort(from defaults: UserDefaults = .standard) -> SortPreference {
        SortPreference(
            field: SortField(rawValue: defaults.integer(forKey: Keys.gallerySortField)) ?? .importDate,
            order: SortOrder(rawValue: defaults.integer(forKey: Keys.gallerySortOrder)) ?? .descending
        )
    }

    nonisolated static func writeGallerySort(_ sort: SortPreference, to defaults: UserDefaults = .standard) {
        defaults.set(sort.field.rawValue, forKey: Keys.gallerySortField)
        defaults.set(sort.order.rawValue, forKey: Keys.gallerySortOrder)
    }

    nonisolated static func readAlbumSort(from defaults: UserDefaults = .standard) -> SortPreference {
        SortPreference(
            field: SortField(rawValue: defaults.integer(forKey: Keys.albumSortField)) ?? .linkedAt,
            order: SortOrder(rawValue: defaults.integer(forKey: Keys.albumSortOrder)) ?? .descending
        )
    }

    nonisolated static func writeAlbumSort(_ sort: SortPreference, to defaults: UserDefaults = .standard) {
        defaults.set(sort.field.rawValue, forKey: Keys.albumSortField)
        defaults.set(sort.order.rawValue, forKey: Keys.albumSortOrder)
    }

    func markBackground() {
        backgroundTimestamp = Date()
    }

    func shouldLockOnForeground() -> Bool {
        guard securityLockTimeout != .never else { return false }
        guard let backgroundTimestamp else { return false }
        if securityLockTimeout == .immediately { return true }
        let elapsed = Date().timeIntervalSince(backgroundTimestamp) * 1000
        return elapsed >= Double(securityLockTimeout.rawValue)
    }

    func resetAll() {
        let domain = Bundle.main.bundleIdentifier!
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
        systemFirstStart = false
        systemDesign = .system
        galleryStartPage = .allFiles
        securityLockTimeout = .fiveMinutes
        biometricAuthenticationEnabled = false
        securityEmergencyLockEnabled = false
        securityIntrusionAlertEnabled = false
        imageViewerLoopVideos = false
        imageViewerMuteVideoPlayer = false
        imageViewerPlaybackSpeed = 1.0
        appLanguage = ""
        captureValidityDays = Self.defaultCaptureValidityDays
    }
}
