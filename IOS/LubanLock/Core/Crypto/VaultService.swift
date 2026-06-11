import Foundation
import LocalAuthentication
import Security

final class VaultProtectionStore {
    static let shared = VaultProtectionStore()
    private let key = "vault_protections"

    func loadAll() -> [VaultProtectionRecord] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([VaultProtectionRecord].self, from: data)) ?? []
    }

    func save(_ records: [VaultProtectionRecord]) {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func getProtection(type: VaultProtectionType) -> VaultProtectionRecord? {
        loadAll().first { $0.type == type }
    }

    func createProtection(_ record: VaultProtectionRecord) {
        var all = loadAll().filter { $0.type != record.type }
        all.append(record)
        save(all)
    }

    func removeProtection(type: VaultProtectionType) {
        save(loadAll().filter { $0.type != type })
    }

    func removeAll() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

final class PasswordVaultProtectionHandler {
    private let crypto = CbcCryptoEngine()

    func create(password: String) throws -> VaultProtectionRecord {
        let salt = randomBytes(count: CryptoConstants.saltSize)
        let iv = randomBytes(count: CryptoConstants.ivSize)
        let vmk = KeyGenerator.generateVaultMasterKey()
        let kek = try KeyGenerator.derivePasswordKeyEncryptionKey(password: password, salt: salt)
        let wrapped = try AESCBC.encrypt(data: vmk, key: kek, iv: iv)

        let params = VaultProtectionParams(
            salt: salt.base64EncodedString(),
            iv: iv.base64EncodedString(),
            kdf: "PBKDF2WithHmacSHA256",
            kdfIterations: CryptoConstants.kekIterations,
            algorithm: "AES/CBC/PKCS7Padding",
            keySize: CryptoConstants.kekKeySize
        )

        return VaultProtectionRecord(
            id: UUID().uuidString,
            type: .password,
            wrappedVMK: wrapped,
            params: params
        )
    }

    func unlock(password: String, protection: VaultProtectionRecord) throws -> Data {
        guard let saltB64 = protection.params.salt,
              let salt = Data(base64Encoded: saltB64),
              let iv = Data(base64Encoded: protection.params.iv) else {
            throw CryptoError.invalidHeader
        }

        let kek = try KeyGenerator.derivePasswordKeyEncryptionKey(password: password, salt: salt)
        return try AESCBC.decrypt(data: protection.wrappedVMK, key: kek, iv: iv)
    }

    private func randomBytes(count: Int) -> Data {
        var data = Data(count: count)
        _ = data.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, count, $0.baseAddress!) }
        return data
    }
}

final class BiometricVaultProtectionHandler {
    private let keychainService = "com.lubanlock.biometric.kek"
    private let keychainAccount = "user_key_wrapper"

    var isAvailable: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    func create(session: VaultSession) async throws -> VaultProtectionRecord {
        let context = LAContext()
        context.localizedReason = "设置生物识别解锁"

        let authenticated = try await context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "验证身份以启用 Face ID / Touch ID 解锁"
        )
        guard authenticated else { throw CryptoError.encryptionFailed(-1) }

        let kek = randomBytes(count: 32)
        let iv = randomBytes(count: CryptoConstants.ivSize)
        let wrapped = try AESCBC.encrypt(data: session.vmk, key: kek, iv: iv)

        try saveKEKToKeychain(kek)

        let params = VaultProtectionParams(
            salt: nil,
            iv: iv.base64EncodedString(),
            kdf: nil,
            kdfIterations: nil,
            algorithm: "AES/CBC/PKCS7Padding",
            keySize: 256
        )

        return VaultProtectionRecord(
            id: UUID().uuidString,
            type: .biometric,
            wrappedVMK: wrapped,
            params: params
        )
    }

    func unlock(protection: VaultProtectionRecord) async throws -> Data {
        let context = LAContext()
        let authenticated = try await context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "使用 Face ID / Touch ID 解锁鲁班锁"
        )
        guard authenticated else { throw CryptoError.encryptionFailed(-1) }

        let kek = try loadKEKFromKeychain()
        guard let iv = Data(base64Encoded: protection.params.iv) else {
            throw CryptoError.invalidHeader
        }
        return try AESCBC.decrypt(data: protection.wrappedVMK, key: kek, iv: iv)
    }

    func reset() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
    }

    private func saveKEKToKeychain(_ kek: Data) throws {
        reset()
        var aclError: Unmanaged<CFError>?
        // .biometryCurrentSet: invalidate this Keychain item if a new fingerprint/face is enrolled.
        // Parity with Android's setInvalidatedByBiometricEnrollment(true).
        let access: SecAccessControl? = SecAccessControlCreateWithFlags(
            kCFAllocatorDefault,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            [.biometryCurrentSet],
            &aclError
        )
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String: kek
        ]
        if let access {
            query[kSecAttrAccessControl as String] = access
        } else {
            query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        }
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw CryptoError.keyDerivationFailed }
    }

    private func loadKEKFromKeychain() throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else {
            throw CryptoError.keyDerivationFailed
        }
        return data
    }

    private func randomBytes(count: Int) -> Data {
        var data = Data(count: count)
        _ = data.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, count, $0.baseAddress!) }
        return data
    }
}

final class VaultService {
    static let shared = VaultService()

    private let store = VaultProtectionStore.shared
    private let passwordHandler = PasswordVaultProtectionHandler()
    private let biometricHandler = BiometricVaultProtectionHandler()

    func canUnlock() -> Bool {
        store.getProtection(type: .password) != nil || store.getProtection(type: .biometric) != nil
    }

    func isSetup(type: VaultProtectionType) -> Bool {
        store.getProtection(type: type) != nil
    }

    func create(request: CreateRequest) async throws {
        switch request {
        case .password(let password):
            let protection = try passwordHandler.create(password: password)
            store.createProtection(protection)
        case .biometric(let session):
            let protection = try await biometricHandler.create(session: session)
            store.createProtection(protection)
        }
    }

    func unlock(request: UnlockRequest) async throws -> VaultSession {
        switch request {
        case .password(let password):
            guard let protection = store.getProtection(type: .password) else {
                throw CryptoError.sessionRequired
            }
            let vmk = try passwordHandler.unlock(password: password, protection: protection)
            return VaultSession(vmk: vmk)
        case .biometric:
            guard let protection = store.getProtection(type: .biometric) else {
                throw CryptoError.sessionRequired
            }
            let vmk = try await biometricHandler.unlock(protection: protection)
            return VaultSession(vmk: vmk)
        }
    }

    func reset(type: VaultProtectionType) {
        store.removeProtection(type: type)
        if type == .biometric {
            biometricHandler.reset()
        }
    }

    func resetAll() {
        store.removeAll()
        biometricHandler.reset()
    }
}
