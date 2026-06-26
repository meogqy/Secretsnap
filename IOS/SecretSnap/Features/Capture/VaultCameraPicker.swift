import SwiftUI
import UniformTypeIdentifiers

enum VaultCameraMode {
    case photo
    case video

    var mediaTypes: [String] {
        switch self {
        case .photo: [UTType.image.identifier]
        case .video: [UTType.movie.identifier]
        }
    }

    var captureMode: UIImagePickerController.CameraCaptureMode {
        switch self {
        case .photo: .photo
        case .video: .video
        }
    }
}

struct VaultCameraPicker: UIViewControllerRepresentable {
    let mode: VaultCameraMode
    let onCapture: (URL) -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.mediaTypes = mode.mediaTypes
        picker.cameraCaptureMode = mode.captureMode
        picker.videoQuality = .typeHigh
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (URL) -> Void
        let onCancel: () -> Void

        init(onCapture: @escaping (URL) -> Void, onCancel: @escaping () -> Void) {
            self.onCapture = onCapture
            self.onCancel = onCancel
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onCancel()
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let url = info[.mediaURL] as? URL {
                onCapture(url)
                return
            }
            if let image = info[.originalImage] as? UIImage,
               let data = DeviceCapabilities.jpegData(from: image, compressionQuality: 0.92) {
                let location = CaptureLocationProvider.shared.currentLocation
                let enriched = ExifMetadataWriter.enrichJPEGDataIfNeeded(data, location: location)
                let url = FileManager.default.temporaryDirectory
                    .appendingPathComponent("capture-\(UUID().uuidString).jpg")
                do {
                    try enriched.write(to: url)
                    onCapture(url)
                } catch {
                    onCancel()
                }
                return
            }
            onCancel()
        }
    }
}
