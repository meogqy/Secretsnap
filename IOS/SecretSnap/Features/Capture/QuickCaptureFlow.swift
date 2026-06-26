import AVFoundation
import CoreLocation
import SwiftUI
@preconcurrency import SwiftData

// MARK: - MediaCaptureManager

/// Permission and capability checks for in-app capture (camera / microphone).
@MainActor
enum MediaCaptureManager {
    static var isCameraAvailable: Bool {
        DeviceCapabilities.isRearCameraAvailable
    }

    static func ensureCameraAccess() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }

    static func ensureMicrophoneAccess() async -> Bool {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            return true
        case .undetermined:
            return await AVAudioApplication.requestRecordPermission()
        default:
            return false
        }
    }

    /// Best-effort location for in-app camera captures (Footprints / EXIF GPS).
    /// Capture still proceeds when the user denies location access.
    @discardableResult
    static func ensureLocationAccessForCapture() async -> Bool {
        await CaptureLocationProvider.shared.prepareForCapture()
    }

    static var cameraPermissionMessage: String {
        L10n.intrusionAlertCameraRequiredMessage
    }

    static var microphonePermissionMessage: String {
        L10n.recordingFailed(L10n.captureRecordAudio)
    }
}

// MARK: - Capture location (EXIF GPS for in-app camera)

@MainActor
final class CaptureLocationProvider: NSObject, CLLocationManagerDelegate {
    static let shared = CaptureLocationProvider()

    private let manager = CLLocationManager()
    private(set) var currentLocation: CLLocation?

    private override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        manager.distanceFilter = 10
    }

    func prepareForCapture() async -> Bool {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            return true
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
            return await waitForAuthorizationDecision()
        default:
            currentLocation = nil
            return false
        }
    }

    func stopUpdates() {
        manager.stopUpdatingLocation()
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        Task { @MainActor in
            currentLocation = latest
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                manager.startUpdatingLocation()
            default:
                currentLocation = nil
            }
        }
    }

    private func waitForAuthorizationDecision() async -> Bool {
        for _ in 0..<30 {
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                manager.startUpdatingLocation()
                return true
            case .denied, .restricted:
                currentLocation = nil
                return false
            default:
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        return manager.authorizationStatus == .authorizedWhenInUse
            || manager.authorizationStatus == .authorizedAlways
    }
}

// MARK: - Capture session

@MainActor
final class VaultCaptureSession: ObservableObject {
    @Published var showValiditySheet = false
    @Published var showCameraPicker = false
    @Published var showAudioRecorder = false
    @Published var pendingCaptureKind: VaultCaptureKind?
    @Published var activeCaptureKind: VaultCaptureKind?
    @Published var cameraMode: VaultCameraMode = .photo
    @Published var captureErrorMessage: String?

    /// When set, ingested media is linked to this album after encryption.
    var targetAlbum: AlbumItem?

    func beginCapture(_ kind: VaultCaptureKind) {
        pendingCaptureKind = kind
        showValiditySheet = true
    }

    func confirmValidityAndCapture() {
        guard let kind = pendingCaptureKind else { return }
        showValiditySheet = false
        pendingCaptureKind = nil
        activeCaptureKind = kind

        Task { @MainActor in
            let authorized: Bool
            switch kind {
            case .photo, .video:
                authorized = await MediaCaptureManager.ensureCameraAccess()
                if !authorized {
                    captureErrorMessage = MediaCaptureManager.cameraPermissionMessage
                    activeCaptureKind = nil
                    return
                }
                _ = await MediaCaptureManager.ensureLocationAccessForCapture()
                if kind == .video {
                    let micAuthorized = await MediaCaptureManager.ensureMicrophoneAccess()
                    if !micAuthorized {
                        captureErrorMessage = MediaCaptureManager.microphonePermissionMessage
                        activeCaptureKind = nil
                        return
                    }
                }
            case .audio:
                authorized = await MediaCaptureManager.ensureMicrophoneAccess()
                if !authorized {
                    captureErrorMessage = MediaCaptureManager.microphonePermissionMessage
                    activeCaptureKind = nil
                    return
                }
            }

            switch kind {
            case .photo:
                cameraMode = .photo
                showCameraPicker = true
            case .video:
                cameraMode = .video
                showCameraPicker = true
            case .audio:
                showAudioRecorder = true
            }
        }
    }

    func ingestCapturedFile(
        url: URL,
        validityDays: Int,
        modelContext: ModelContext,
        keepSessionOpen: Bool = false
    ) {
        guard let kind = activeCaptureKind ?? inferredKind(for: url) else { return }
        Task { @MainActor in
            do {
                try await VaultCaptureService.ingestCapture(
                    from: url,
                    kind: kind,
                    validityDays: validityDays,
                    album: targetAlbum,
                    modelContext: modelContext
                )
                if !keepSessionOpen {
                    activeCaptureKind = nil
                }
            } catch {
                captureErrorMessage = error.localizedDescription
                if !keepSessionOpen {
                    activeCaptureKind = nil
                }
            }
        }
    }

    private func inferredKind(for url: URL) -> VaultCaptureKind? {
        let type = PhotoType.from(url: url)
        if type.isAudio { return .audio }
        if type.isVideo { return .video }
        if type.isImage { return .photo }
        return nil
    }
}

// MARK: - Quick capture menu

struct QuickCaptureMenu: View {
    let onPhoto: () -> Void
    let onVideo: () -> Void
    let onAudio: () -> Void

    var body: some View {
        Menu {
            Button(action: onPhoto) {
                Label(L10n.captureTakePhoto, systemImage: "camera")
            }
            .accessibilityIdentifier("capture.menu.photo")
            Button(action: onVideo) {
                Label(L10n.captureTakeVideo, systemImage: "video")
            }
            .accessibilityIdentifier("capture.menu.video")
            Button(action: onAudio) {
                Label(L10n.captureRecordAudio, systemImage: "mic")
            }
            .accessibilityIdentifier("capture.menu.audio")
        } label: {
            Image(systemName: "plus.circle.fill")
                .font(.title3)
                .symbolRenderingMode(.hierarchical)
        }
        .accessibilityLabel(L10n.captureAddMenu)
        .accessibilityIdentifier("capture.add.menu")
    }
}

// MARK: - Presentation modifier

private struct VaultCaptureFlowModifier: ViewModifier {
    @ObservedObject var session: VaultCaptureSession
    @ObservedObject var config: AppConfig
    @Environment(\.modelContext) private var modelContext

    func body(content: Content) -> some View {
        content
            .vaultSheet(isPresented: $session.showValiditySheet, detents: [.medium, .large]) {
                ContentValiditySheet(validityDays: $config.captureValidityDays) {
                    session.confirmValidityAndCapture()
                }
            }
            .fullScreenCover(isPresented: $session.showCameraPicker) {
                if session.cameraMode == .photo {
                    VaultBurstCameraView(
                        onCapture: { url in
                            session.ingestCapturedFile(
                                url: url,
                                validityDays: config.captureValidityDays,
                                modelContext: modelContext,
                                keepSessionOpen: true
                            )
                        },
                        onDone: {
                            CaptureLocationProvider.shared.stopUpdates()
                            session.showCameraPicker = false
                            session.activeCaptureKind = nil
                        },
                        onCancel: {
                            CaptureLocationProvider.shared.stopUpdates()
                            session.showCameraPicker = false
                            session.activeCaptureKind = nil
                        }
                    )
                    .ignoresSafeArea()
                } else {
                    VaultContinuousVideoView(
                        onCapture: { url in
                            session.ingestCapturedFile(
                                url: url,
                                validityDays: config.captureValidityDays,
                                modelContext: modelContext,
                                keepSessionOpen: true
                            )
                        },
                        onDone: {
                            CaptureLocationProvider.shared.stopUpdates()
                            session.showCameraPicker = false
                            session.activeCaptureKind = nil
                        },
                        onCancel: {
                            CaptureLocationProvider.shared.stopUpdates()
                            session.showCameraPicker = false
                            session.activeCaptureKind = nil
                        }
                    )
                    .ignoresSafeArea()
                }
            }
            .fullScreenCover(isPresented: $session.showAudioRecorder) {
                AudioRecordingView(
                    onSave: { url in
                        session.showAudioRecorder = false
                        session.ingestCapturedFile(
                            url: url,
                            validityDays: config.captureValidityDays,
                            modelContext: modelContext
                        )
                    },
                    onCancel: { session.showAudioRecorder = false }
                )
            }
            .alert(L10n.error, isPresented: Binding(
                get: { session.captureErrorMessage != nil },
                set: { if !$0 { session.captureErrorMessage = nil } }
            )) {
                Button(L10n.ok) { session.captureErrorMessage = nil }
            } message: {
                if let message = session.captureErrorMessage {
                    Text(message)
                }
            }
    }
}

extension View {
    func vaultCaptureFlow(session: VaultCaptureSession, config: AppConfig) -> some View {
        modifier(VaultCaptureFlowModifier(session: session, config: config))
    }
}
