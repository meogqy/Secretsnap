import Foundation
import LocalAuthentication
import Security
import CryptoKit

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

    func create(password: String, type: VaultProtectionType = .password) throws -> VaultProtectionRecord {
        try protectionRecord(vmk: KeyGenerator.generateVaultMasterKey(), password: password, type: type)
    }

    func rewrap(vmk: Data, password: String, type: VaultProtectionType) throws -> VaultProtectionRecord {
        try protectionRecord(vmk: vmk, password: password, type: type)
    }

    private func protectionRecord(vmk: Data, password: String, type: VaultProtectionType) throws -> VaultProtectionRecord {
        let salt = randomBytes(count: CryptoConstants.saltSize)
        let iv = randomBytes(count: CryptoConstants.ivSize)
        let kek = try KeyGenerator.derivePasswordKeyEncryptionKey(password: password, salt: salt)
        let wrapped = try AESCBC.encrypt(data: vmk, key: kek, iv: iv)

        let params = VaultProtectionParams(
            salt: salt.base64EncodedString(),
            iv: iv.base64EncodedString(),
            kdf: "PBKDF2WithHmacSHA256",
            kdfIterations: CryptoConstants.kekIterations,
            algorithm: "AES/CBC/PKCS7Padding",
            keySize: CryptoConstants.kekKeySize,
            vmkDigest: Self.vmkDigest(for: vmk)
        )

        return VaultProtectionRecord(
            id: UUID().uuidString,
            type: type,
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
        let vmk = try AESCBC.decrypt(data: protection.wrappedVMK, key: kek, iv: iv)
        try Self.validateVMK(vmk, expectedDigest: protection.params.vmkDigest)
        return vmk
    }

    static func vmkDigest(for vmk: Data) -> String {
        Data(SHA256.hash(data: vmk).prefix(8)).base64EncodedString()
    }

    static func validateVMK(_ vmk: Data, expectedDigest: String?) throws {
        guard vmk.count == 32 else { throw CryptoError.invalidPassword }
        if let expectedDigest, Self.vmkDigest(for: vmk) != expectedDigest {
            throw CryptoError.invalidPassword
        }
    }

    /// Backfill digest for vaults created before verifier support.
    static func migrateVerifierIfNeeded(vmk: Data) {
        guard let protection = VaultProtectionStore.shared.getProtection(type: .password) else { return }
        guard protection.params.vmkDigest == nil else { return }
        var params = protection.params
        params.vmkDigest = vmkDigest(for: vmk)
        let updated = VaultProtectionRecord(
            id: protection.id,
            type: .password,
            wrappedVMK: protection.wrappedVMK,
            params: params
        )
        VaultProtectionStore.shared.createProtection(updated)
    }

    private func randomBytes(count: Int) -> Data {
        var data = Data(count: count)
        _ = data.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, count, $0.baseAddress!) }
        return data
    }
}

final class BiometricVaultProtectionHandler {
    private let keychainService = "com.secretsnap.biometric.kek"
    private let keychainAccount = "user_key_wrapper"
    // Process-wide mutex so a failed/in-flight LAContext call cannot be
    // re-entered (SwiftUI view re-creation, system-level retry, etc.).
    private static let lock = NSLock()
    private static var inFlight: Bool = false
    // Cooldown timestamp: after a Face ID prompt (success/failure/cancel) we
    // refuse to launch a new one for `cooldown` seconds. iOS 26.5 has a
    // observable behaviour where a quick second evaluatePolicy call on the
    // same context is re-presented by the system as a new Face ID prompt,
    // which the user sees as "the app asked multiple times in a row".
    private static var lastPromptEndedAt: Date?
    private static let cooldown: TimeInterval = 30

    var isAvailable: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    /// `true` when the system Face ID UI is currently in front of the user
    /// (i.e. an `evaluatePolicy` is in flight). Public so the UI can disable
    /// its own "try again" button while a prompt is visible.
    var isPromptInFlight: Bool {
        BiometricVaultProtectionHandler.lock.withLock {
            BiometricVaultProtectionHandler.inFlight
        }
    }

    func create(session: VaultSession) async throws -> VaultProtectionRecord {
        try await runEvaluation(reason: L10n.biometricEnableReason) { context in
            let kek = randomBytes(count: 32)
            let iv = randomBytes(count: CryptoConstants.ivSize)
            let wrapped = try AESCBC.encrypt(data: session.vmk, key: kek, iv: iv)
            try saveKEKToKeychain(kek)
            return VaultProtectionRecord(
                id: UUID().uuidString,
                type: .biometric,
                wrappedVMK: wrapped,
                params: VaultProtectionParams(
                    salt: nil,
                    iv: iv.base64EncodedString(),
                    kdf: nil,
                    kdfIterations: nil,
                    algorithm: "AES/CBC/PKCS7Padding",
                    keySize: 256
                )
            )
        }
    }

    func unlock(protection: VaultProtectionRecord) async throws -> Data {
        return try await runEvaluation(reason: L10n.biometricUnlock) { context in
            let kek = try loadKEKFromKeychain(context: context)
            guard let iv = Data(base64Encoded: protection.params.iv) else {
                throw CryptoError.invalidHeader
            }
            return try AESCBC.decrypt(data: protection.wrappedVMK, key: kek, iv: iv)
        }
    }

    /// Shared evaluation core. Encapsulates the re-entry + cooldown guards
    /// and guarantees that a single fresh `LAContext` instance is used per
    /// call. The same context is passed to Keychain reads via
    /// `kSecUseAuthenticationContext` so iOS does not present a second Face
    /// ID sheet immediately after `evaluatePolicy` succeeds.
    private func runEvaluation<T>(
        reason: String,
        body: (LAContext) throws -> T
    ) async throws -> T {
        let acquired: Bool = BiometricVaultProtectionHandler.lock.withLock {
            if BiometricVaultProtectionHandler.inFlight {
                return false
            }
            if let last = BiometricVaultProtectionHandler.lastPromptEndedAt,
               Date().timeIntervalSince(last) < BiometricVaultProtectionHandler.cooldown {
                return false
            }
            BiometricVaultProtectionHandler.inFlight = true
            return true
        }
        if !acquired {
            throw CryptoError.biometricAlreadyInFlight
        }

        let context = LAContext()
        context.localizedFallbackTitle = ""
        context.localizedCancelTitle = L10n.biometricCancel
        // Reuse the successful `evaluatePolicy` result for the Keychain
        // read that follows in the same attempt (prevents back-to-back prompts).
        context.touchIDAuthenticationAllowableReuseDuration = 10

        do {
            let ok = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            guard ok else { throw CryptoError.encryptionFailed(-1) }
            let result = try body(context)
            context.invalidate()
            await Self.markPromptFinished()
            return result
        } catch {
            context.invalidate()
            await Self.markPromptFinished()
            throw error
        }
    }

    @MainActor
    private static func markPromptFinished() {
        lock.withLock {
            inFlight = false
            lastPromptEndedAt = Date()
        }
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

    private func loadKEKFromKeychain(context: LAContext) throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecUseAuthenticationContext as String: context,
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

    /// Read-only snapshot of the last prompt's end time, for UI gating.
    /// Lives on the type so SwiftUI views can read it without exposing
    /// the underlying `private` static to other files.
    static var lastPromptEndedSnapshot: Date? {
        lock.withLock { lastPromptEndedAt }
    }
}

final class VaultService {
    static let shared = VaultService()

    private let store = VaultProtectionStore.shared
    private let passwordHandler = PasswordVaultProtectionHandler()
    private let biometricHandler = BiometricVaultProtectionHandler()

    var isDecoyConfigured: Bool {
        store.getProtection(type: .decoyPassword) != nil
    }

    func canUnlock() -> Bool {
        store.getProtection(type: .password) != nil
            || store.getProtection(type: .decoyPassword) != nil
            || store.getProtection(type: .biometric) != nil
    }

    func isSetup(type: VaultProtectionType) -> Bool {
        store.getProtection(type: type) != nil
    }

    func create(request: CreateRequest) async throws {
        switch request {
        case .password(let password):
            let protection = try passwordHandler.create(password: password, type: .password)
            store.createProtection(protection)
        case .decoyPassword(let password):
            try validateDecoyPassword(password)
            let protection = try passwordHandler.create(password: password, type: .decoyPassword)
            store.createProtection(protection)
        case .biometric(let session):
            let protection = try await biometricHandler.create(session: session)
            store.createProtection(protection)
        }
    }

    func unlock(request: UnlockRequest) async throws -> (VaultSession, VaultScope) {
        switch request {
        case .password(let password):
            if let protection = store.getProtection(type: .password),
               let vmk = try? passwordHandler.unlock(password: password, protection: protection) {
                return (VaultSession(vmk: vmk), .primary)
            }
            if let protection = store.getProtection(type: .decoyPassword),
               let vmk = try? passwordHandler.unlock(password: password, protection: protection) {
                return (VaultSession(vmk: vmk), .decoy)
            }
            throw CryptoError.invalidPassword
        case .biometric:
            guard let protection = store.getProtection(type: .biometric) else {
                throw CryptoError.sessionRequired
            }
            let vmk = try await biometricHandler.unlock(protection: protection)
            return (VaultSession(vmk: vmk), .primary)
        }
    }

    func changeDecoyPassword(from oldPassword: String, to newPassword: String) async throws {
        guard let protection = store.getProtection(type: .decoyPassword) else {
            throw CryptoError.sessionRequired
        }
        let vmk = try passwordHandler.unlock(password: oldPassword, protection: protection)
        try validateDecoyPassword(newPassword)
        store.removeProtection(type: .decoyPassword)
        let updated = try passwordHandler.rewrap(vmk: vmk, password: newPassword, type: .decoyPassword)
        store.createProtection(updated)
    }

    private func validateDecoyPassword(_ password: String) throws {
        guard let primary = store.getProtection(type: .password) else { return }
        if (try? passwordHandler.unlock(password: password, protection: primary)) != nil {
            throw CryptoError.passwordSameAsPrimary
        }
    }

    @MainActor
    func reset(type: VaultProtectionType) {
        store.removeProtection(type: type)
        if type == .biometric {
            biometricHandler.reset()
        }
        if type == .decoyPassword {
            VaultFileStorage.shared.deleteAll(scope: .decoy)
            try? VaultDataStore.shared.wipeDecoyDatabase()
        }
    }

    @MainActor
    func resetPrimaryPassword(vmk: Data, newPassword: String) throws {
        store.removeProtection(type: .password)
        store.removeProtection(type: .biometric)
        biometricHandler.reset()
        let protection = try passwordHandler.rewrap(vmk: vmk, password: newPassword, type: .password)
        store.createProtection(protection)
    }

    @MainActor
    func applyBackupPasswordProtection(from meta: BackupMetaV5) {
        guard let wrappedVMK = Data(base64Encoded: meta.wrappedVMK) else { return }
        store.removeProtection(type: .biometric)
        biometricHandler.reset()
        store.createProtection(
            VaultProtectionRecord(
                id: UUID().uuidString,
                type: .password,
                wrappedVMK: wrappedVMK,
                params: meta.params
            )
        )
    }

    func resetAll() {
        store.removeAll()
        biometricHandler.reset()
        PasswordRecoveryService.shared.removeRecovery()
    }
}
