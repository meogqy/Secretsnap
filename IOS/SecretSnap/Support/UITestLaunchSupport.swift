import Foundation
import AVFoundation
import UIKit
@preconcurrency import SwiftData

/// Launch-argument hooks for simulator UI / functional tests.
@MainActor
enum UITestLaunchSupport {
    private(set) static var isActive = false
    private(set) static var premiumGallery = false

    static let enabledFlag = "-UITesting"
    static let resetFlag = "-UITestResetState"
    static let skipOnboardingFlag = "-UITestSkipOnboarding"
    static let seedVaultFlag = "-UITestSeedVault"
    static let fastPaywallFlag = "-UITestFastPaywall"
    static let premiumFlag = "-UITestPremium"
    static let seedVideoFlag = "-UITestSeedVideo"
    /// When present, import every JPG / PNG / HEIC / MP4 / MOV in
    /// `iOS/data/translations/` into the freshly seeded vault. This lets
    /// visual review of the gallery / viewer / video player happen against
    /// real production assets instead of the placeholder gradients and
    /// synthesised MP4 that `-UITestSeedVault` / `-UITestSeedVideo` would
    /// otherwise generate.
    static let seedFromDataFlag = "-UITestSeedFromData"
    /// After the next successful unlock, import `Documents/seed_media/` (ASO harness warm path).
    static let seedFromDataAfterUnlockFlag = "-UITestSeedFromDataAfterUnlock"
    /// When present, the gallery boots directly into multi-select mode with
    /// all visible photos selected. Used for screenshot validation of the
    /// batch delete bottom-bar (where Apple Photos' trash button lives).
    static let autoSelectAllFlag = "-UITestAutoSelectAll"
    /// Opens the restore-backup password sheet when Settings appears (L10n screenshots).
    static let showRestorePasswordFlag = "-UITestShowRestorePassword"
    /// Shows forgot-password on Unlock and skips WhatsNew dismissal in UITest bootstrap.
    static let showForgotPasswordFlag = "-UITestShowForgotPassword"
    /// Forces the What's New sheet on first entry to main tabs.
    static let showWhatsNewFlag = "-UITestShowWhatsNew"
    /// Pre-configures security-question recovery for unlock flow screenshots.
    static let seedRecoveryFlag = "-UITestSeedRecovery"
    /// Keeps Private Transfer on the idle preview (no auto receive/send on appear).
    static let disableTransferAutoStartFlag = "-UITestDisableTransferAutoStart"
    static var isEnabled: Bool {
        isActive || ProcessInfo.processInfo.arguments.contains(enabledFlag)
    }

    static var fastPaywall: Bool {
        isEnabled && ProcessInfo.processInfo.arguments.contains(fastPaywallFlag)
    }

    static var showRestorePasswordSheet: Bool {
        isEnabled && ProcessInfo.processInfo.arguments.contains(showRestorePasswordFlag)
    }

    static var showForgotPasswordLink: Bool {
        isEnabled && ProcessInfo.processInfo.arguments.contains(showForgotPasswordFlag)
    }

    static var showWhatsNewSheet: Bool {
        isEnabled && ProcessInfo.processInfo.arguments.contains(showWhatsNewFlag)
    }

    static var disableTransferAutoStart: Bool {
        isEnabled && ProcessInfo.processInfo.arguments.contains(disableTransferAutoStartFlag)
    }

    static var testPassword: String {
        ProcessInfo.processInfo.environment["UITEST_PASSWORD"] ?? "TestPass1234"
    }

    /// Called from `SecretSnapApp.init` before RevenueCat configure (MainActor).
    static func applySubscriptionOverrideFromLaunchEnvironment() {
        guard ProcessInfo.processInfo.arguments.contains(enabledFlag) else { return }
        syncFlagsFromLaunchArguments()
        UserSubscriptionManager.shared.setPremiumOverrideForTesting(premiumGallery)
    }

    private static func syncFlagsFromLaunchArguments() {
        isActive = true
        premiumGallery = ProcessInfo.processInfo.arguments.contains(premiumFlag)
            || ProcessInfo.processInfo.environment["UITEST_PREMIUM"] == "1"
    }

    static func prepareForTesting() {
        guard ProcessInfo.processInfo.arguments.contains(enabledFlag) else { return }
        syncFlagsFromLaunchArguments()

        let shouldReset = ProcessInfo.processInfo.arguments.contains(resetFlag)
        let shouldSkipOnboarding = ProcessInfo.processInfo.arguments.contains(skipOnboardingFlag)
        let shouldSeedVault = ProcessInfo.processInfo.arguments.contains(seedVaultFlag)

        if shouldReset {
            resetPersistentState()
        }

        if shouldSkipOnboarding {
            AppConfig.shared.systemFirstStart = false
        }

        UserSubscriptionManager.shared.setPremiumOverrideForTesting(premiumGallery)

        if shouldSeedVault {
            seedVaultIfNeeded(password: testPassword)
        }

        if shouldSeedVault, ProcessInfo.processInfo.arguments.contains(seedVideoFlag) {
            seedSampleVideoIfNeeded()
        }

        if shouldSeedVault, ProcessInfo.processInfo.arguments.contains(seedFromDataFlag) {
            Task { @MainActor in await seedFromDataIfNeeded() }
        }

        if shouldReset && !shouldSkipOnboarding && !shouldSeedVault {
            AppConfig.shared.systemFirstStart = true
        }

        if !AppConfig.latestFeatureReleaseID.isEmpty {
            if showWhatsNewSheet {
                AppConfig.shared.lastShownFeatureVersion = ""
            } else {
                AppConfig.shared.lastShownFeatureVersion = AppConfig.latestFeatureReleaseID
            }
        }

        AppConfig.shared.securityLockTimeout = .never
        AppConfig.shared.securityIntrusionAlertEnabled = false
        AppConfig.shared.biometricAuthenticationEnabled = false

        if showForgotPasswordLink {
            UnlockAttemptTracker.shared.simulateFailuresForTesting(UnlockAttemptTracker.failureThreshold)
        }

        seedRecoveryIfNeeded()
    }

    /// Called from `AppCoordinator` after unlock reaches the main vault UI.
    /// Runs asynchronously so unlock UI can dismiss Loading… (avoid MainActor deadlock).
    @MainActor
    static func seedFromDataAfterUnlockIfNeeded() {
        guard isEnabled,
              ProcessInfo.processInfo.arguments.contains(seedFromDataAfterUnlockFlag) else { return }
        Task { await seedFromDataIfNeeded() }
    }

    private static func seedRecoveryIfNeeded() {
        guard ProcessInfo.processInfo.arguments.contains(seedRecoveryFlag) else { return }
        guard VaultService.shared.canUnlock() else { return }
        guard !PasswordRecoveryService.shared.isConfigured else { return }

        let semaphore = DispatchSemaphore(value: 0)
        Task { @MainActor in
            defer { semaphore.signal() }
            do {
                let (_, scope) = try await VaultService.shared.unlock(request: .password(testPassword))
                guard scope == .primary, let vmk = SessionRepository.shared.session?.vmk else { return }
                try PasswordRecoveryService.shared.configure(
                    preset: .firstPet,
                    customQuestion: nil,
                    answer: "uitest-recovery",
                    rescueEmail: nil,
                    vmk: vmk
                )
                SessionRepository.shared.lock()
            } catch {
                AppLogger.error("seed recovery failed: \(error)", category: .uiTest)
            }
        }
        _ = semaphore.wait(timeout: .now() + 15)
    }

    private static func resetPersistentState() {
        SessionRepository.shared.lock()
        VaultService.shared.resetAll()
        VaultFileStorage.shared.deleteAll(scope: .primary)
        VaultFileStorage.shared.deleteAll(scope: .decoy)
        IntrusionAlertService.shared.deleteAll()
        UnlockAttemptTracker.shared.reset()
        try? VaultDataStore.shared.wipeDecoyDatabase()
        VaultDataStore.shared.setActiveScope(.primary)

        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
            UserDefaults.standard.synchronize()
        }
        if let groupDefaults = UserDefaults(suiteName: AppConfig.appGroupID) {
            for key in groupDefaults.dictionaryRepresentation().keys {
                groupDefaults.removeObject(forKey: key)
            }
        }

        AppConfig.shared.resetAll()
    }

    private static func seedVaultIfNeeded(password: String) {
        guard !VaultService.shared.canUnlock() else {
            AppConfig.shared.systemFirstStart = false
            return
        }

        let semaphore = DispatchSemaphore(value: 0)
        var seedError: Error?
        Task.detached {
            do {
                try await VaultService.shared.create(request: .password(password))
            } catch {
                seedError = error
            }
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 15)
        if let seedError {
            AppLogger.error("seed vault failed: \(seedError)", category: .uiTest)
        }
        AppConfig.shared.systemFirstStart = false
    }

    /// Synthesises a tiny 3-second 240×320 mp4 in a temp directory and imports
    /// it into the primary vault. Lets video-related UI tests boot into a
    /// viewer with a real playable track without needing an external asset.
    /// Runs synchronously by offloading the encode to a background queue
    /// and waiting on a semaphore — the SwiftData insert itself is small
    /// enough to do on the main thread.
    /// Imports every JPG / PNG / HEIC / MP4 / MOV dropped into the app
    /// sandbox's `Documents/seed_media/` directory. This is meant to be
    /// populated by the host (e.g. `cp` from `iOS/data/translations/` via
    /// `simctl get_app_container`) so that screenshot validation runs
    /// against the same production assets the marketing / design team
    /// reviews, instead of the synthetic gradients and the 3-second
    /// encoded clip produced by `seedSampleVideoIfNeeded()`.
    ///
    /// UITest-only ingest of `Documents/seed_media/` into the unlocked vault.
    @MainActor
    private static func seedFromDataIfNeeded() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        let context = VaultDataStore.shared.activeContainer.mainContext

        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let seedDir = docs.appendingPathComponent("seed_media", isDirectory: true)
        guard fm.fileExists(atPath: seedDir.path) else {
            AppLogger.warning("seed_media/ missing at \(seedDir.path)", category: .uiTest)
            return
        }

        let allowed: Set<String> = ["jpg", "jpeg", "png", "heic", "mp4", "mov", "m4v"]
        let urls: [URL]
        do {
            urls = try fm.contentsOfDirectory(at: seedDir, includingPropertiesForKeys: nil)
                .filter { allowed.contains($0.pathExtension.lowercased()) }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }
        } catch {
            AppLogger.error("read seed_media/ failed: \(error)", category: .uiTest)
            return
        }
        guard !urls.isEmpty else { return }

        for url in urls {
            do {
                _ = try await PhotoRepository().ingestVaultFile(
                    from: url,
                    modelContext: context,
                    vmk: vmk,
                    displayName: url.deletingPathExtension().lastPathComponent
                )
            } catch {
                AppLogger.error("import \(url.lastPathComponent) failed: \(error)", category: .uiTest)
            }
        }

        seedLocalizedAlbumsFromSeededMedia(context: context)
    }

    static func normalizedASOLocale(_ language: String?) -> String {
        guard let language, !language.isEmpty else { return "en" }
        if language.hasPrefix("zh-Hans") { return "zh-Hans" }
        if language.hasPrefix("zh-Hant") { return "zh-Hant" }
        if let dash = language.firstIndex(of: "-") {
            return String(language[..<dash])
        }
        return language
    }

    private static let asoAlbumNameTable: [String: (family: String, travel: String, video: String)] = [
        "en":      ("Family", "Travel", "Video"),
        "zh-Hans":  ("家人", "旅行", "视频"),
        "zh-Hant":  ("家人", "旅行", "視頻"),
        "ja":      ("ファミリー", "旅行", "ビデオ"),
        "ko":      ("가족", "여행", "비디오"),
        "de":      ("Familie", "Reisen", "Video"),
        "fr":      ("Famille", "Voyage", "Vidéo"),
        "es":      ("Familia", "Viaje", "Vídeo"),
        "pt":      ("Família", "Viagem", "Vídeo"),
        "it":      ("Famiglia", "Viaggio", "Video"),
        "ru":      ("Семья", "Путешествия", "Видео"),
        "vi":      ("Gia đình", "Du lịch", "Video"),
        "th":      ("ครอบครัว", "ท่องเที่ยว", "วิดีโอ"),
        "hi":      ("परिवार", "यात्रा", "वीडियो"),
        "bn":      ("পরিবার", "ভ্রমণ", "ভিডিও"),
        "pa":      ("ਪਰਿਵਾਰ", "ਯਾਤਰਾ", "ਵੀਡੀਓ"),
        "mr":      ("कुटुंब", "प्रवास", "व्हिडिओ"),
        "ml":      ("കുടുംബം", "യാത്ര", "വീഡിയോ"),
        "ta":      ("குடும்பம்", "பயணம்", "வீடியோ"),
        "te":      ("కుటుంబం", "ప్రయాణం", "వీడియో"),
        "kn":      ("ಕುಟುಂಬ", "ಪ್ರವಾಸ", "ವೀಡಿಯೋ"),
        "gu":      ("પરિવાર", "પ્રવાસ", "વીડિયો"),
        "or":      ("ପରିବାର", "ଭ୍ରମଣ", "ଭିଡ଼ିଓ"),
        "pl":      ("Rodzina", "Podróż", "Wideo"),
        "nl":      ("Familie", "Reizen", "Video"),
        "cs":      ("Rodina", "Cestování", "Video"),
        "hr":      ("Obitelj", "Putovanje", "Video"),
        "ro":      ("Familie", "Călătorie", "Video"),
        "sv":      ("Familj", "Resa", "Video"),
        "sk":      ("Rodina", "Cestovanie", "Video"),
        "sl":      ("Družina", "Potovanje", "Video"),
        "uk":      ("Сім'я", "Подорож", "Відео"),
        "el":      ("Οικογένεια", "Ταξίδι", "Βίντεο"),
        "hu":      ("Család", "Utazás", "Videó"),
        "da":      ("Familie", "Reise", "Video"),
        "fi":      ("Perhe", "Matka", "Video"),
        "nb":      ("Familie", "Reise", "Video"),
        "ca":      ("Família", "Viatge", "Vídeo"),
        "tr":      ("Aile", "Seyahat", "Video"),
        "ms":      ("Keluarga", "Perjalanan", "Video"),
        "id":      ("Keluarga", "Perjalanan", "Video"),
    ]

    /// Reads `seed_media/` filenames, groups by prefix, and creates 3 albums
    /// (Family / Travel / Video) with the current-locale name. Used by ASO
    /// screenshot automation so each locale's gallery shows three named albums
    /// seeded from `iOS/material/`.
    private static func seedLocalizedAlbumsFromSeededMedia(context: ModelContext) {
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let seedDir = docs.appendingPathComponent("seed_media", isDirectory: true)
        guard fm.fileExists(atPath: seedDir.path) else { return }

        let allowed: Set<String> = ["jpg", "jpeg", "png", "heic", "mp4", "mov", "m4v"]
        guard let urls = try? fm.contentsOfDirectory(at: seedDir, includingPropertiesForKeys: nil)
            .filter({ allowed.contains($0.pathExtension.lowercased()) })
        else { return }

        // Group by prefix
        var groups: [String: [URL]] = [:]
        for url in urls {
            let name = url.deletingPathExtension().lastPathComponent.lowercased()
            if name.hasPrefix("family_") { groups["family", default: []].append(url) }
            else if name.hasPrefix("travel_") { groups["travel", default: []].append(url) }
            else if name.hasPrefix("video_") { groups["video", default: []].append(url) }
        }
        guard !groups.isEmpty else { return }

        let currentLocale = normalizedASOLocale(Locale.preferredLanguages.first)
        let names = asoAlbumNameTable[currentLocale] ?? asoAlbumNameTable["en"]!

        // Map: prefix → album name in current locale
        let prefixToName: [String: String] = [
            "family": names.family,
            "travel": names.travel,
            "video":  names.video,
        ]

        let albumRepo = AlbumRepository()

        // For each prefix, find-or-create album, then link matching photos
        for (prefix, fileURLs) in groups {
            let albumName = prefixToName[prefix] ?? prefix.capitalized

            // Find existing album (case-insensitive) or create new
            let existing = (try? context.fetch(
                FetchDescriptor<AlbumItem>()
            ))?.first { $0.name.localizedCaseInsensitiveCompare(albumName) == .orderedSame }

            let album: AlbumItem
            if let existing {
                album = existing
            } else {
                do {
                    album = try albumRepo.create(name: albumName, modelContext: context)
                } catch {
                    AppLogger.error("seed album \(albumName) failed: \(error)", category: .uiTest)
                    continue
                }
            }

            // Match ingested PhotoItem.fileName (includes extension) to seed file basenames.
            let stems = Set(
                fileURLs.map { $0.deletingPathExtension().lastPathComponent.lowercased() }
            )
            let fullNames = Set(fileURLs.map { $0.lastPathComponent.lowercased() })
            let photos: [PhotoItem]
            do {
                photos = try context.fetch(FetchDescriptor<PhotoItem>())
                    .filter { photo in
                        let name = photo.fileName.lowercased()
                        if fullNames.contains(name) { return true }
                        let stem = (photo.fileName as NSString).deletingPathExtension.lowercased()
                        return stems.contains(stem)
                    }
            } catch {
                AppLogger.error("fetch photos failed: \(error)", category: .uiTest)
                continue
            }

            if photos.isEmpty {
                AppLogger.warning(
                    "no photos matched for album \(albumName) (prefix \(prefix))",
                    category: .uiTest
                )
                continue
            }
            do {
                try albumRepo.link(photos: photos, to: album, modelContext: context)
            } catch {
                AppLogger.error("link photos to \(albumName) failed: \(error)", category: .uiTest)
            }
        }
    }

    private static func seedSampleVideoIfNeeded() {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        let context = VaultDataStore.shared.activeContainer.mainContext

        // Skip if we already have at least one video in the vault.
        let existing = (try? context.fetch(
            FetchDescriptor<PhotoItem>(predicate: #Predicate { $0.typeRaw == 4 })
        )) ?? []
        if !existing.isEmpty { return }

        guard let url = writeSyntheticClipSync() else {
            AppLogger.error("seed video encode failed", category: .uiTest)
            return
        }

        let semaphore = DispatchSemaphore(value: 0)
        Task { @MainActor in
            defer { semaphore.signal() }
            do {
                _ = try await PhotoRepository().ingestVaultFile(
                    from: url,
                    modelContext: context,
                    vmk: vmk,
                    displayName: "sample-clip"
                )
                try? FileManager.default.removeItem(at: url)
            } catch {
                AppLogger.error("seed video failed: \(error)", category: .uiTest)
            }
        }
        // Block until the import finishes. 25s ceiling to keep the build
        // green on slower simulators.
        _ = semaphore.wait(timeout: .now() + 25)
    }

    /// Writes a 3-second 240×320 mp4 with a hue-sweep animation. Returns
    /// the file URL on success. Synchronous so it can run from a background
    /// dispatch queue without an event loop.
    private static func writeSyntheticClipSync() -> URL? {
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("uitest-seed-\(UUID().uuidString).mp4")
        guard let writer = try? AVAssetWriter(outputURL: output, fileType: .mp4) else { return nil }
        let width = 240
        let height = 320
        let fps: Int32 = 24
        let totalFrames = fps * 3

        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        input.expectsMediaDataInRealTime = false

        let attrs: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ]
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input,
            sourcePixelBufferAttributes: attrs
        )

        guard writer.canAdd(input) else { return nil }
        writer.add(input)
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)

        // Inline encode: synchronously pump frames into the writer from the
        // caller's dispatch queue. We deliberately do NOT use
        // `requestMediaDataWhenReady` because it relies on the run loop and
        // would deadlock when called from a background queue without one.
        for frameIndex in 0..<Int(totalFrames) {
            // Spin briefly until the input is ready (writer may be a few
            // hundred ms behind on cold hardware).
            var spin = 0
            while !input.isReadyForMoreMediaData && spin < 200 {
                Thread.sleep(forTimeInterval: 0.005)
                spin += 1
            }

            var pixelBuffer: CVPixelBuffer?
            let status = CVPixelBufferCreate(
                kCFAllocatorDefault,
                width, height,
                kCVPixelFormatType_32BGRA,
                attrs as CFDictionary,
                &pixelBuffer
            )
            guard status == kCVReturnSuccess, let pb = pixelBuffer else { continue }
            CVPixelBufferLockBaseAddress(pb, [])
            if let base = CVPixelBufferGetBaseAddress(pb) {
                let bytesPerRow = CVPixelBufferGetBytesPerRow(pb)
                let hue = CGFloat(frameIndex) / CGFloat(totalFrames)
                let color = UIColor(hue: hue, saturation: 0.7, brightness: 0.85, alpha: 1)
                var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                color.getRed(&r, green: &g, blue: &b, alpha: &a)
                let bi = UInt8(b * 255), gi = UInt8(g * 255), ri = UInt8(r * 255)
                let pixels = base.assumingMemoryBound(to: UInt8.self)
                for y in 0..<height {
                    for x in 0..<width {
                        let offset = y * bytesPerRow + x * 4
                        pixels[offset] = bi
                        pixels[offset + 1] = gi
                        pixels[offset + 2] = ri
                        pixels[offset + 3] = 255
                    }
                }
            }
            CVPixelBufferUnlockBaseAddress(pb, [])

            let presentationTime = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
            adaptor.append(pb, withPresentationTime: presentationTime)
        }
        input.markAsFinished()

        let finishSemaphore = DispatchSemaphore(value: 0)
        writer.finishWriting { finishSemaphore.signal() }
        _ = finishSemaphore.wait(timeout: .now() + 20)
        return writer.status == .completed ? output : nil
    }
}
