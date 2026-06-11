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
    static let appGroupID = "group.com.lubanlock.app"

    @Published var systemFirstStart: Bool {
        didSet { defaults.set(systemFirstStart, forKey: Keys.systemFirstStart) }
    }
    @Published var systemDesign: AppThemeMode {
        didSet { defaults.set(systemDesign.rawValue, forKey: Keys.systemDesign) }
    }
    @Published var galleryStartPage: StartPage {
        didSet { defaults.set(galleryStartPage.rawValue, forKey: Keys.galleryStartPage) }
    }
    @Published var securityAllowScreenshots: Bool {
        didSet { defaults.set(securityAllowScreenshots, forKey: Keys.allowScreenshots) }
    }
    @Published var securityLockTimeout: LockTimeout {
        didSet { defaults.set(securityLockTimeout.rawValue, forKey: Keys.lockTimeout) }
    }
    @Published var deleteImportedFiles: Bool {
        didSet { defaults.set(deleteImportedFiles, forKey: Keys.deleteImported) }
    }
    @Published var deleteExportedFiles: Bool {
        didSet { defaults.set(deleteExportedFiles, forKey: Keys.deleteExported) }
    }
    @Published var biometricAuthenticationEnabled: Bool {
        didSet { defaults.set(biometricAuthenticationEnabled, forKey: Keys.biometricEnabled) }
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

    var justFinishedSetup = false
    private(set) var backgroundTimestamp: Date?

    private enum Keys {
        static let systemFirstStart = "system^firstStart"
        static let systemDesign = "system^design"
        static let galleryStartPage = "gallery^startPage"
        static let allowScreenshots = "security^allowScreenshots"
        static let lockTimeout = "security^lockTimeout"
        static let deleteImported = "advanced^deleteImportedFiles"
        static let deleteExported = "advanced^deleteExportedFiles"
        static let biometricEnabled = "security^biometricAuthenticationEnabled"
        static let loopVideos = "imageViewer^loopVideo"
        static let muteVideos = "imageViewer^muteVideoPlayer"
        static let playbackSpeed = "imageViewer^playbackSpeed"
        static let gallerySortField = "sort^galleryField"
        static let gallerySortOrder = "sort^galleryOrder"
        static let albumSortField = "sort^albumField"
        static let albumSortOrder = "sort^albumOrder"
        static let lastFeatureVersion = "system^lastFeatureVersion"
    }

    private init() {
        systemFirstStart = defaults.object(forKey: Keys.systemFirstStart) as? Bool ?? true
        systemDesign = AppThemeMode(rawValue: defaults.string(forKey: Keys.systemDesign) ?? "") ?? .system
        galleryStartPage = StartPage(rawValue: defaults.string(forKey: Keys.galleryStartPage) ?? "") ?? .allFiles
        securityAllowScreenshots = defaults.bool(forKey: Keys.allowScreenshots)
        let timeoutRaw = defaults.integer(forKey: Keys.lockTimeout)
        securityLockTimeout = LockTimeout(rawValue: timeoutRaw == 0 && defaults.object(forKey: Keys.lockTimeout) == nil ? 300_000 : timeoutRaw) ?? .fiveMinutes
        deleteImportedFiles = defaults.bool(forKey: Keys.deleteImported)
        deleteExportedFiles = defaults.bool(forKey: Keys.deleteExported)
        biometricAuthenticationEnabled = defaults.bool(forKey: Keys.biometricEnabled)
        imageViewerLoopVideos = defaults.bool(forKey: Keys.loopVideos)
        imageViewerMuteVideoPlayer = defaults.bool(forKey: Keys.muteVideos)
        imageViewerPlaybackSpeed = defaults.object(forKey: Keys.playbackSpeed) as? Float ?? 1.0
        lastShownFeatureVersion = defaults.string(forKey: Keys.lastFeatureVersion) ?? ""
    }

    func gallerySort() -> SortPreference {
        SortPreference(
            field: SortField(rawValue: defaults.integer(forKey: Keys.gallerySortField)) ?? .importDate,
            order: SortOrder(rawValue: defaults.integer(forKey: Keys.gallerySortOrder)) ?? .descending
        )
    }

    func setGallerySort(_ sort: SortPreference) {
        defaults.set(sort.field.rawValue, forKey: Keys.gallerySortField)
        defaults.set(sort.order.rawValue, forKey: Keys.gallerySortOrder)
    }

    func albumSort() -> SortPreference {
        SortPreference(
            field: SortField(rawValue: defaults.integer(forKey: Keys.albumSortField)) ?? .linkedAt,
            order: SortOrder(rawValue: defaults.integer(forKey: Keys.albumSortOrder)) ?? .descending
        )
    }

    func setAlbumSort(_ sort: SortPreference) {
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
        securityAllowScreenshots = false
        securityLockTimeout = .fiveMinutes
        deleteImportedFiles = false
        deleteExportedFiles = false
        biometricAuthenticationEnabled = false
        imageViewerLoopVideos = false
        imageViewerMuteVideoPlayer = false
        imageViewerPlaybackSpeed = 1.0
    }
}
