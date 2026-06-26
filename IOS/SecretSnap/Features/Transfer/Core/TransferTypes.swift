import Foundation

enum TransferMode: String, Codable, Sendable {
    case native
}

enum SnapTransferError: LocalizedError {
    case connectionFailed(String)
    case connectionTimeout
    case transferFailed(String)
    case checksumMismatch

    var errorDescription: String? {
        switch self {
        case .connectionFailed(let message): return message
        case .connectionTimeout: return L10n.privateTransferConnectionTimeout
        case .transferFailed(let message): return message
        case .checksumMismatch: return L10n.privateTransferChecksumFailed
        }
    }
}

enum TransferRole: Sendable {
    case sender
    case receiver
}

struct TransferCapabilities: OptionSet, Sendable {
    let rawValue: Int

    static let nativeDiscovery = Self(rawValue: 1 << 0)
    static let reliableStream = Self(rawValue: 1 << 1)
}

struct PeerDescriptor: Equatable, Identifiable, Sendable {
    let id: String
    let displayName: String
    /// Base64 ephemeral ECDH public key advertised during discovery.
    let ephemeralPublicKeyBase64: String?

    init(
        id: String,
        displayName: String,
        ephemeralPublicKeyBase64: String? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.ephemeralPublicKeyBase64 = ephemeralPublicKeyBase64
    }
}

struct TransferSessionInfo: Equatable, Sendable {
    let peerEphemeralPublicKeyBase64: String
    let mode: TransferMode
}

struct TransferStartContext: Sendable {
    let role: TransferRole
}
