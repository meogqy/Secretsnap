import AVFoundation
import SwiftUI
import UIKit

// MARK: - SwiftUI bridge

/// In-app video camera that stays open across multiple clips.
/// Each record → stop cycle encrypts one clip into the vault; the session ends
/// only when the user taps Done or Cancel.
struct VaultContinuousVideoView: UIViewControllerRepresentable {
    let onCapture: (URL) -> Void
    let onDone: () -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture, onDone: onDone, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> VaultContinuousVideoViewController {
        let controller = VaultContinuousVideoViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VaultContinuousVideoViewController, context: Context) {}

    final class Coordinator: NSObject, VaultContinuousVideoViewControllerDelegate {
        let onCapture: (URL) -> Void
        let onDone: () -> Void
        let onCancel: () -> Void

        init(
            onCapture: @escaping (URL) -> Void,
            onDone: @escaping () -> Void,
            onCancel: @escaping () -> Void
        ) {
            self.onCapture = onCapture
            self.onDone = onDone
            self.onCancel = onCancel
        }

        func continuousVideo(_ controller: VaultContinuousVideoViewController, didCapture url: URL) {
            onCapture(url)
        }

        func continuousVideoDidFinish(_ controller: VaultContinuousVideoViewController) {
            onDone()
        }

        func continuousVideoDidCancel(_ controller: VaultContinuousVideoViewController) {
            onCancel()
        }
    }
}

// MARK: - Native-style record button

/// Matches the iOS Camera video shutter: white ring, red circle when idle,
/// red rounded square while recording.
private final class NativeVideoRecordButton: UIControl {
    private enum Metrics {
        static let controlSize: CGFloat = 76
        static let ringBorderWidth: CGFloat = 4
        static let idleInnerDiameter: CGFloat = 62
        static let recordingInnerSide: CGFloat = 28
        static let recordingCornerRadius: CGFloat = 6
    }

    private(set) var isRecording = false

    private let ringView = UIView()
    private let innerView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityIdentifier = "capture.video.record"

        ringView.isUserInteractionEnabled = false
        ringView.backgroundColor = .clear
        ringView.layer.borderColor = UIColor.white.cgColor
        ringView.layer.borderWidth = Metrics.ringBorderWidth
        ringView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(ringView)

        innerView.isUserInteractionEnabled = false
        innerView.backgroundColor = .systemRed
        innerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(innerView)

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: Metrics.controlSize),
            heightAnchor.constraint(equalToConstant: Metrics.controlSize),
            ringView.centerXAnchor.constraint(equalTo: centerXAnchor),
            ringView.centerYAnchor.constraint(equalTo: centerYAnchor),
            ringView.widthAnchor.constraint(equalToConstant: Metrics.controlSize),
            ringView.heightAnchor.constraint(equalToConstant: Metrics.controlSize),
            innerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            innerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            innerView.widthAnchor.constraint(equalToConstant: Metrics.idleInnerDiameter),
            innerView.heightAnchor.constraint(equalToConstant: Metrics.idleInnerDiameter),
        ])

        ringView.layer.cornerRadius = Metrics.controlSize / 2
        innerView.layer.cornerRadius = Metrics.idleInnerDiameter / 2
        updateAccessibilityLabel()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setRecording(_ recording: Bool, animated: Bool) {
        guard recording != isRecording else { return }
        isRecording = recording
        updateAccessibilityLabel()

        let scale = Metrics.recordingInnerSide / Metrics.idleInnerDiameter
        let updates = {
            if recording {
                self.innerView.transform = CGAffineTransform(scaleX: scale, y: scale)
                self.innerView.layer.cornerRadius = Metrics.recordingCornerRadius / scale
            } else {
                self.innerView.transform = .identity
                self.innerView.layer.cornerRadius = Metrics.idleInnerDiameter / 2
            }
        }

        if animated {
            UIView.animate(
                withDuration: 0.28,
                delay: 0,
                usingSpringWithDamping: 0.72,
                initialSpringVelocity: 0.35
            ) {
                updates()
            }
        } else {
            updates()
        }
    }

    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1 : 0.45
        }
    }

    private func updateAccessibilityLabel() {
        accessibilityLabel = isRecording ? L10n.recordingInProgress : L10n.captureTakeVideo
    }
}

// MARK: - UIKit camera

protocol VaultContinuousVideoViewControllerDelegate: AnyObject {
    func continuousVideo(_ controller: VaultContinuousVideoViewController, didCapture url: URL)
    func continuousVideoDidFinish(_ controller: VaultContinuousVideoViewController)
    func continuousVideoDidCancel(_ controller: VaultContinuousVideoViewController)
}

final class VaultContinuousVideoViewController: UIViewController {
    weak var delegate: VaultContinuousVideoViewControllerDelegate?

    private let session = AVCaptureSession()
    private let movieOutput = AVCaptureMovieFileOutput()
    private let sessionQueue = DispatchQueue(label: "com.secretsnap.continuous-video", qos: .userInitiated)
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var isSessionConfigured = false

    private enum Phase {
        case idle
        case recording
        case stopping
    }

    private var phase: Phase = .idle
    private var discardCurrentClip = false
    private var clipCount = 0
    private var recordingTimer: Timer?
    private var recordingStartedAt: Date?

    private let minimumClipDuration: TimeInterval = 1.0

    private let controlsContainer = UIView()
    private let cancelButton = UIButton(type: .system)
    private let doneButton = UIButton(type: .system)
    private let recordButton = NativeVideoRecordButton()
    private let statusLabel = UILabel()
    private let recordingHUD = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
    private let recordingDot = UIView()
    private let recordingTimeLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureControls()
        configureAudioSession()
        configureSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopRecordingTimer()
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if self.movieOutput.isRecording {
                self.discardCurrentClip = true
                self.movieOutput.stopRecording()
            }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    override var prefersStatusBarHidden: Bool { true }

    private enum CaptureRotation {
        /// iOS 17+ `videoRotationAngle` for portrait (replaces `.portrait` orientation).
        static let portraitAngle: CGFloat = 90
    }

    private func configureAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(
                .playAndRecord,
                mode: .videoRecording,
                options: [.defaultToSpeaker, .allowBluetoothHFP]
            )
            try audioSession.setActive(true)
        } catch {
            AppLogger.error("Video audio session failed: \(error)", category: .general)
        }
    }

    private func configureControls() {
        controlsContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controlsContainer)

        cancelButton.setTitle(L10n.cancel, for: .normal)
        cancelButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        cancelButton.tintColor = .white
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.addSubview(cancelButton)

        doneButton.setTitle(L10n.ok, for: .normal)
        doneButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        doneButton.tintColor = .white
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.addSubview(doneButton)

        statusLabel.font = .systemFont(ofSize: 13, weight: .medium)
        statusLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 2
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.addSubview(statusLabel)

        recordingHUD.layer.cornerRadius = 18
        recordingHUD.clipsToBounds = true
        recordingHUD.isHidden = true
        recordingHUD.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.addSubview(recordingHUD)

        recordingDot.backgroundColor = .systemRed
        recordingDot.layer.cornerRadius = 4
        recordingDot.translatesAutoresizingMaskIntoConstraints = false
        recordingHUD.contentView.addSubview(recordingDot)

        recordingTimeLabel.font = .monospacedDigitSystemFont(ofSize: 16, weight: .semibold)
        recordingTimeLabel.textColor = .white
        recordingTimeLabel.text = "0:00"
        recordingTimeLabel.translatesAutoresizingMaskIntoConstraints = false
        recordingHUD.contentView.addSubview(recordingTimeLabel)

        recordButton.addTarget(self, action: #selector(recordTapped), for: .touchUpInside)
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.addSubview(recordButton)

        NSLayoutConstraint.activate([
            controlsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            controlsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            controlsContainer.topAnchor.constraint(equalTo: view.topAnchor),
            controlsContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            cancelButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            cancelButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),

            doneButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            doneButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),

            recordingHUD.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordingHUD.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            recordingHUD.heightAnchor.constraint(equalToConstant: 36),

            recordingDot.leadingAnchor.constraint(equalTo: recordingHUD.contentView.leadingAnchor, constant: 14),
            recordingDot.centerYAnchor.constraint(equalTo: recordingHUD.contentView.centerYAnchor),
            recordingDot.widthAnchor.constraint(equalToConstant: 8),
            recordingDot.heightAnchor.constraint(equalToConstant: 8),

            recordingTimeLabel.leadingAnchor.constraint(equalTo: recordingDot.trailingAnchor, constant: 8),
            recordingTimeLabel.trailingAnchor.constraint(equalTo: recordingHUD.contentView.trailingAnchor, constant: -14),
            recordingTimeLabel.centerYAnchor.constraint(equalTo: recordingHUD.contentView.centerYAnchor),

            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),

            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.bottomAnchor.constraint(equalTo: recordButton.topAnchor, constant: -20),
            statusLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),
        ])

        refreshChrome(animated: false)
    }

    private func configureSession() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.session.beginConfiguration()
            self.session.sessionPreset = .high

            guard
                let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                let videoInput = try? AVCaptureDeviceInput(device: camera),
                self.session.canAddInput(videoInput)
            else {
                self.session.commitConfiguration()
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    self.delegate?.continuousVideoDidCancel(self)
                }
                return
            }
            self.session.addInput(videoInput)

            if let microphone = AVCaptureDevice.default(for: .audio),
               let audioInput = try? AVCaptureDeviceInput(device: microphone),
               self.session.canAddInput(audioInput) {
                self.session.addInput(audioInput)
            }

            guard self.session.canAddOutput(self.movieOutput) else {
                self.session.commitConfiguration()
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    self.delegate?.continuousVideoDidCancel(self)
                }
                return
            }
            self.session.addOutput(self.movieOutput)
            if let connection = self.movieOutput.connection(with: .video) {
                if connection.isVideoStabilizationSupported {
                    connection.preferredVideoStabilizationMode = .auto
                }
                Self.applyPortraitRotation(to: connection)
            }

            self.session.commitConfiguration()
            self.isSessionConfigured = true
            self.session.startRunning()

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.attachPreviewIfNeeded()
                self.refreshChrome(animated: false)
            }
        }
    }

    private func attachPreviewIfNeeded() {
        guard previewLayer == nil else { return }
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.insertSublayer(layer, at: 0)
        previewLayer = layer
        if let previewConnection = layer.connection,
           let captureConnection = movieOutput.connection(with: .video) {
            Self.syncPreviewRotation(previewConnection, to: captureConnection)
        } else if let previewConnection = layer.connection {
            Self.applyPortraitRotation(to: previewConnection)
        }
    }

    /// Applies portrait capture rotation using iOS 17+ `videoRotationAngle`.
    private static func applyPortraitRotation(to connection: AVCaptureConnection) {
        let angle = CaptureRotation.portraitAngle
        guard connection.isVideoRotationAngleSupported(angle) else { return }
        connection.videoRotationAngle = angle
    }

    private static func syncPreviewRotation(
        _ previewConnection: AVCaptureConnection,
        to captureConnection: AVCaptureConnection
    ) {
        let angle = captureConnection.videoRotationAngle
        guard previewConnection.isVideoRotationAngleSupported(angle) else { return }
        previewConnection.videoRotationAngle = angle
    }

    @objc private func cancelTapped() {
        guard phase != .stopping else { return }
        HapticFeedback.lightImpact()
        if phase == .recording {
            discardCurrentClip = true
            stopRecording()
            return
        }
        delegate?.continuousVideoDidCancel(self)
    }

    @objc private func doneTapped() {
        guard phase == .idle else { return }
        HapticFeedback.lightImpact()
        delegate?.continuousVideoDidFinish(self)
    }

    @objc private func recordTapped() {
        guard isSessionConfigured else { return }

        switch phase {
        case .idle:
            beginRecording()
        case .recording:
            stopRecording()
        case .stopping:
            break
        }
    }

    private func beginRecording() {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("clip-\(UUID().uuidString).mov")
        discardCurrentClip = false
        phase = .recording
        HapticFeedback.mediumImpact()
        startRecordingTimer()
        refreshChrome(animated: true)

        sessionQueue.async { [weak self] in
            guard let self else { return }
            guard !self.movieOutput.isRecording else { return }
            self.movieOutput.startRecording(to: url, recordingDelegate: self)
        }
    }

    private func stopRecording() {
        phase = .stopping
        HapticFeedback.lightImpact()
        refreshChrome(animated: true)

        sessionQueue.async { [weak self] in
            guard let self else { return }
            guard self.movieOutput.isRecording else {
                DispatchQueue.main.async { [weak self] in
                    self?.resetToIdlePhase()
                }
                return
            }
            self.movieOutput.stopRecording()
        }
    }

    private func resetToIdlePhase() {
        phase = .idle
        stopRecordingTimer()
        refreshChrome(animated: true)
    }

    private func refreshChrome(animated: Bool) {
        let isRecording = phase == .recording
        let isStopping = phase == .stopping

        recordButton.isEnabled = isSessionConfigured && !isStopping
        recordButton.setRecording(isRecording, animated: animated)

        recordingHUD.isHidden = !isRecording
        statusLabel.isHidden = isRecording

        cancelButton.isEnabled = !isStopping
        doneButton.isEnabled = phase == .idle

        let topAlpha: CGFloat = isRecording ? 0.35 : 1
        cancelButton.alpha = topAlpha
        doneButton.alpha = topAlpha

        if !isRecording {
            statusLabel.text = clipCount == 0
                ? L10n.captureVideoSessionHint
                : L10n.captureVideoClipCount(clipCount)
        }

        let doneTitle = clipCount > 0
            ? L10n.captureBurstDone(clipCount)
            : L10n.ok
        doneButton.setTitle(doneTitle, for: .normal)
    }

    private func startRecordingTimer() {
        recordingStartedAt = Date()
        recordingTimeLabel.text = "0:00"
        recordingTimer?.invalidate()
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let start = self.recordingStartedAt else { return }
                self.recordingTimeLabel.text = Self.formatElapsed(Date().timeIntervalSince(start))
            }
        }
    }

    private func stopRecordingTimer() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        recordingStartedAt = nil
        recordingTimeLabel.text = "0:00"
    }

    nonisolated private static func formatElapsed(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private static func clipDuration(at url: URL) async -> TimeInterval {
        let asset = AVURLAsset(url: url)
        guard let duration = try? await asset.load(.duration) else { return 0 }
        let seconds = CMTimeGetSeconds(duration)
        return seconds.isFinite && seconds >= 0 ? seconds : 0
    }

    @MainActor
    private func handleFinishedRecording(at url: URL, shouldDiscard: Bool) async {
        defer { refreshChrome(animated: true) }

        if shouldDiscard {
            try? FileManager.default.removeItem(at: url)
            resetToIdlePhase()
            if clipCount == 0 {
                delegate?.continuousVideoDidCancel(self)
            }
            return
        }

        let duration = await Self.clipDuration(at: url)
        guard duration >= minimumClipDuration else {
            try? FileManager.default.removeItem(at: url)
            resetToIdlePhase()
            presentTooShortAlert()
            return
        }

        clipCount += 1
        phase = .idle
        stopRecordingTimer()
        delegate?.continuousVideo(self, didCapture: url)
    }
}

extension VaultContinuousVideoViewController: AVCaptureFileOutputRecordingDelegate {
    func fileOutput(
        _ output: AVCaptureFileOutput,
        didStartRecordingTo fileURL: URL,
        from connections: [AVCaptureConnection]
    ) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.phase == .recording else { return }
            if self.recordingStartedAt == nil {
                self.startRecordingTimer()
            }
        }
    }

    func fileOutput(
        _ output: AVCaptureFileOutput,
        didFinishRecordingTo outputFileURL: URL,
        from connections: [AVCaptureConnection],
        error: Error?
    ) {
        let shouldDiscard = discardCurrentClip
        let finishedURL = outputFileURL

        if let error {
            let success = (error as NSError).userInfo[AVErrorRecordingSuccessfullyFinishedKey] as? Bool == true
            if !success {
                AppLogger.error("Video clip failed: \(error)", category: .general)
                try? FileManager.default.removeItem(at: finishedURL)
                DispatchQueue.main.async { [weak self] in
                    self?.resetToIdlePhase()
                }
                return
            }
        }

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            Task { @MainActor in
                await self.handleFinishedRecording(at: finishedURL, shouldDiscard: shouldDiscard)
            }
        }
    }
}

extension VaultContinuousVideoViewController {
    private func presentTooShortAlert() {
        let alert = UIAlertController(
            title: L10n.error,
            message: L10n.recordingTooShort,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: L10n.ok, style: .default))
        present(alert, animated: true)
    }
}
