import Foundation

enum VaultScope: String, Codable {
    case primary
    case decoy
}

enum VaultProtectionType: String, Codable {
    case password
    case decoyPassword
    case biometric
}

struct VaultProtectionParams: Codable, Equatable {
    var salt: String?
    var iv: String
    var kdf: String?
    var kdfIterations: Int?
    var algorithm: String
    var keySize: Int
    /// First 8 bytes of SHA256(vmk), base64. Used to reject wrong passwords reliably.
    var vmkDigest: String?
}

struct VaultProtectionRecord: Codable, Identifiable, Equatable {
    let id: String
    let type: VaultProtectionType
    let wrappedVMK: Data
    let params: VaultProtectionParams
}

struct VaultSession {
    let vmk: Data
}

enum UnlockRequest {
    case password(String)
    case biometric
}

enum CreateRequest {
    case password(String)
    case decoyPassword(String)
    case biometric(session: VaultSession)
}

@MainActor
final class SessionRepository: ObservableObject {
    static let shared = SessionRepository()

    @Published private(set) var session: VaultSession?
    @Published private(set) var vaultScope: VaultScope = .primary

    var isUnlocked: Bool { session != nil }
    var isDecoySession: Bool { vaultScope == .decoy }

    func setSession(_ session: VaultSession, scope: VaultScope = .primary) {
        self.session = session
        self.vaultScope = scope
    }

    func requireSession() throws -> VaultSession {
        guard let session else { throw CryptoError.sessionRequired }
        return session
    }

    func lock() {
        session = nil
        vaultScope = .primary
    }
}
