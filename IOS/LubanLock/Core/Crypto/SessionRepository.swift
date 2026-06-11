import Foundation

enum VaultProtectionType: String, Codable {
    case password
    case biometric
}

struct VaultProtectionParams: Codable, Equatable {
    var salt: String?
    var iv: String
    var kdf: String?
    var kdfIterations: Int?
    var algorithm: String
    var keySize: Int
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
    case biometric(session: VaultSession)
}

@MainActor
final class SessionRepository: ObservableObject {
    static let shared = SessionRepository()

    @Published private(set) var session: VaultSession?

    var isUnlocked: Bool { session != nil }

    func setSession(_ session: VaultSession) {
        self.session = session
    }

    func requireSession() throws -> VaultSession {
        guard let session else { throw CryptoError.sessionRequired }
        return session
    }

    func lock() {
        session = nil
    }
}
