import SwiftUI

struct AudioRecordingView: View {
    let onSave: (URL) -> Void
    let onCancel: () -> Void

    @StateObject private var controller = AudioCaptureController()
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(L10n.cancel) {
                        HapticFeedback.lightImpact()
                        controller.cancel()
                        onCancel()
                    }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                if controller.phase == .recording {
                    recordingHUD
                        .padding(.top, 12)
                }

                Spacer()

                VStack(spacing: 24) {
                    if controller.phase == .recording {
                        AudioWaveformView(
                            samples: controller.waveform.samples,
                            accentColor: .red
                        )
                        .frame(height: 72)
                        .padding(.horizontal, 24)

                        Text(formatElapsed(controller.elapsed))
                            .font(.system(size: 44, weight: .light, design: .monospaced))
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                    } else {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.white.opacity(0.9))
                            .symbolEffect(.pulse, options: .repeating.speed(0.6))

                        Text(L10n.recordingTapStart)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.75))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }

                Spacer()

                NativeAudioRecordButton(isRecording: controller.phase == .recording) {
                    Task { await handleRecordTap() }
                }
                .padding(.bottom, 24)
            }
            .padding(.top, 8)
        }
        .preferredColorScheme(.dark)
        .alert(L10n.error, isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button(L10n.ok) { errorMessage = nil }
        } message: {
            if let errorMessage { Text(errorMessage) }
        }
    }

    private var recordingHUD: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.red)
                .frame(width: 8, height: 8)
            Text(L10n.recordingInProgress)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private func handleRecordTap() async {
        if controller.phase == .recording {
            HapticFeedback.lightImpact()
            do {
                let url = try await controller.stop()
                HapticFeedback.notification(.success)
                onSave(url)
            } catch {
                HapticFeedback.notification(.warning)
                errorMessage = error.localizedDescription
            }
        } else {
            HapticFeedback.mediumImpact()
            do {
                try controller.start()
            } catch {
                HapticFeedback.notification(.warning)
                errorMessage = error.localizedDescription
            }
        }
    }

    private func formatElapsed(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
