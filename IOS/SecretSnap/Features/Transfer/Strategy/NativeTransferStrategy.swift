import Foundation

@MainActor
final class NativeTransferStrategy {
    let transport = NativeTransferTransport()

    var isAvailable: Bool { true }

    func disconnect() {
        transport.disconnect()
    }
}
