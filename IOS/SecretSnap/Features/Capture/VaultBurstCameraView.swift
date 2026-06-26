import AVFoundation
import SwiftUI
import UIKit

// MARK: - SwiftUI bridge

/// In-app photo camera that stays open for continuous (burst) capture.
/// Each shutter press encrypts one frame into the vault; the session ends only
/// when the user taps Done or Cancel — unlike `UIImagePickerController`, which
/// dismisses after a single shot.
struct VaultBurstCameraView: UIViewControllerRepresentable {
    let onCapture: (URL) -> Void
    let onDone: () -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture, onDone: onDone, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> VaultBurstCameraViewController {
        let controller = VaultBurstCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VaultBurstCameraViewController, context: Context) {}

    final class Coordinator: NSObject, VaultBurstCameraViewControllerDelegate {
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

        func burstCamera(_ controller: VaultBurstCameraViewController, didCapture url: URL) {
            onCapture(url)
        }

        func burstCameraDidFinish(_ controller: VaultBurstCameraViewController) {
            onDone()
        }

        func burstCameraDidCancel(_ controller: VaultBurstCameraViewController) {
            onCancel()
        }
    }
}

// MARK: - UIKit camera

protocol VaultBurstCameraViewControllerDelegate: AnyObject {
    func burstCamera(_ controller: VaultBurstCameraViewController, didCapture url: URL)
    func burstCameraDidFinish(_ controller: VaultBurstCameraViewController)
    func burstCameraDidCancel(_ controller: VaultBurstCameraViewController)
}

final class VaultBurstCameraViewController: UIViewController {
    weak var delegate: VaultBurstCameraViewControllerDelegate?

    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.secretsnap.burst-camera", qos: .userInitiated)
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var isSessionConfigured = false
    private var isCapturing = false
    private var captureCount = 0

    private let cancelButton = UIButton(type: .system)
    private let doneButton = UIButton(type: .system)
    private let shutterButton = UIButton(type: .custom)
    private let countLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureControls()
        configureSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Task { @MainActor in
            CaptureLocationProvider.shared.stopUpdates()
        }
        sessionQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
        }
    }

    override var prefersStatusBarHidden: Bool { true }

    private func configureControls() {
        cancelButton.setTitle(L10n.cancel, for: .normal)
        cancelButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        cancelButton.tintColor = .white
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cancelButton)

        doneButton.setTitle(L10n.ok, for: .normal)
        doneButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        doneButton.tintColor = .white
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(doneButton)

        countLabel.font = .systemFont(ofSize: 13, weight: .medium)
        countLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        countLabel.textAlignment = .center
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(countLabel)
        refreshCountLabel()

        shutterButton.backgroundColor = .white
        shutterButton.layer.cornerRadius = 34
        shutterButton.layer.borderWidth = 4
        shutterButton.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        shutterButton.addTarget(self, action: #selector(shutterTapped), for: .touchUpInside)
        shutterButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(shutterButton)

        NSLayoutConstraint.activate([
            cancelButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            cancelButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),

            doneButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            doneButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),

            shutterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shutterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -28),
            shutterButton.widthAnchor.constraint(equalToConstant: 68),
            shutterButton.heightAnchor.constraint(equalToConstant: 68),

            countLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            countLabel.bottomAnchor.constraint(equalTo: shutterButton.topAnchor, constant: -12),
        ])
    }

    private func configureSession() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.session.beginConfiguration()
            self.session.sessionPreset = .photo

            guard
                let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                let input = try? AVCaptureDeviceInput(device: device),
                self.session.canAddInput(input),
                self.session.canAddOutput(self.photoOutput)
            else {
                self.session.commitConfiguration()
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    self.delegate?.burstCameraDidCancel(self)
                }
                return
            }

            self.session.addInput(input)
            self.session.addOutput(self.photoOutput)
            if #available(iOS 16.0, *) {
                self.photoOutput.maxPhotoDimensions = self.photoOutput.maxPhotoDimensions
            }
            self.session.commitConfiguration()
            self.isSessionConfigured = true
            self.session.startRunning()

            DispatchQueue.main.async { [weak self] in
                self?.attachPreviewIfNeeded()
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
    }

    @objc private func cancelTapped() {
        HapticFeedback.lightImpact()
        delegate?.burstCameraDidCancel(self)
    }

    @objc private func doneTapped() {
        HapticFeedback.lightImpact()
        delegate?.burstCameraDidFinish(self)
    }

    @objc private func shutterTapped() {
        guard !isCapturing else { return }
        HapticFeedback.lightImpact()
        isCapturing = true
        shutterButton.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        UIView.animate(withDuration: 0.18, delay: 0, usingSpringWithDamping: 0.72, initialSpringVelocity: 0.4) {
            self.shutterButton.transform = .identity
        }

        sessionQueue.async { [weak self] in
            guard let self, self.isSessionConfigured else {
                DispatchQueue.main.async { self?.isCapturing = false }
                return
            }
            let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            if #available(iOS 16.0, *) {
                settings.maxPhotoDimensions = self.photoOutput.maxPhotoDimensions
            }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    private func refreshCountLabel() {
        if captureCount == 0 {
            countLabel.text = L10n.captureBurstHint
        } else {
            countLabel.text = L10n.captureBurstCount(captureCount)
        }
        let doneTitle = captureCount > 0
            ? L10n.captureBurstDone(captureCount)
            : L10n.ok
        doneButton.setTitle(doneTitle, for: .normal)
    }
}

extension VaultBurstCameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        defer {
            DispatchQueue.main.async { [weak self] in
                self?.isCapturing = false
            }
        }

        if let error {
            AppLogger.error("Burst capture failed: \(error)", category: .general)
            return
        }
        guard let rawData = photo.fileDataRepresentation() else { return }

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let location = CaptureLocationProvider.shared.currentLocation
            let data = ExifMetadataWriter.enrichJPEGDataIfNeeded(rawData, location: location)

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("burst-\(UUID().uuidString).jpg")
            do {
                try data.write(to: url)
            } catch {
                AppLogger.error("Burst temp write failed: \(error)", category: .general)
                return
            }

            self.captureCount += 1
            self.refreshCountLabel()
            self.delegate?.burstCamera(self, didCapture: url)
        }
    }
}
