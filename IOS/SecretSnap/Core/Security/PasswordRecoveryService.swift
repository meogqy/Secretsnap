import Foundation
import CryptoKit

// MARK: - Models

enum SecurityQuestionPreset: String, CaseIterable, Identifiable, Codable {
    case elementaryTeacher
    case firstPet
    case motherMaiden
    case birthCity
    case custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .elementaryTeacher: return L10n.recoveryQuestionElementaryTeacher
        case .firstPet: return L10n.recoveryQuestionFirstPet
        case .motherMaiden: return L10n.recoveryQuestionMotherMaiden
        case .birthCity: return L10n.recoveryQuestionBirthCity
        case .custom: return L10n.recoveryQuestionCustom
        }
    }
}

struct SecurityRecoveryRecord: Codable, Equatable {
    let question: String
    let preset: SecurityQuestionPreset?
    let answerSalt: String
    let answerHash: String
    let rescueEmailHash: String?
    let wrappedVMK: Data
    let recoverySalt: String
    let recoveryIV: String
    let vmkDigest: String
}

enum PasswordRecoveryError: LocalizedError {
    case notConfigured
    case invalidAnswer
    case lockout(until: Date)
    case answerRequired
    case questionRequired

    var errorDescription: String? {
        switch self {
        case .notConfigured: return L10n.recoveryNotConfigured
        case .invalidAnswer: return L10n.recoveryWrongAnswer
        case .lockout(let until):
            let remaining = max(0, Int(until.timeIntervalSinceNow))
            let minutes = max(1, (remaining + 59) / 60)
            return L10n.recoveryLockout(minutes)
        case .answerRequired: return L10n.recoveryAnswerRequired
        case .questionRequired: return L10n.recoveryQuestionRequired
        }
    }
}

// MARK: - Answer normalization & hashing

enum SecurityAnswerHasher {
    static func normalize(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func normalizeEmail(_ email: String) -> String {
        normalize(email)
    }

    static func hash(salt: Data, normalizedValue: String) -> Data {
        var payload = salt
        payload.append(Data(normalizedValue.utf8))
        return Data(SHA256.hash(data: payload))
    }

    static func randomSalt() -> Data {
        var bytes = Data(count: 16)
        _ = bytes.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 16, $0.baseAddress!) }
        return bytes
    }
}

// MARK: - Unlock attempt tracking

@MainActor
final class UnlockAttemptTracker: ObservableObject {
    static let shared = UnlockAttemptTracker()

    static let failureThreshold = 5

    @Published private(set) var consecutiveFailures = 0

    var showForgotPassword: Bool { consecutiveFailures >= Self.failureThreshold }

    func recordFailure() {
        consecutiveFailures += 1
    }

    func recordSuccess() {
        consecutiveFailures = 0
    }

    func reset() {
        consecutiveFailures = 0
    }

    /// UITest: surface the forgot-password link without five real failures.
    func simulateFailuresForTesting(_ count: Int) {
        consecutiveFailures = max(0, count)
    }
}

// MARK: - Recovery service

/// Local security-question recovery. Stores only salted hashes for answers/emails;
/// VMK is wrapped with a key derived from the normalized answer (PBKDF2).
final class PasswordRecoveryService {
    static let shared = PasswordRecoveryService()

    private let storageKey = "security_recovery_record"
    private let failedAttemptsKey = "security_recovery_failed_attempts"
    private let lockoutUntilKey = "security_recovery_lockout_until"
    private let maxRecoveryAttempts = 5
    private let lockoutSeconds: TimeInterval = 15 * 60

    private let defaults = UserDefaults.standard
    private let passwordHandler = PasswordVaultProtectionHandler()

    var isConfigured: Bool { loadRecord() != nil }

    var configuredQuestion: String? { loadRecord()?.question }

    var hasRescueEmail: Bool { loadRecord()?.rescueEmailHash != nil }

    // MARK: Setup

    func configure(
        preset: SecurityQuestionPreset,
        customQuestion: String?,
        answer: String,
        rescueEmail: String?,
        vmk: Data
    ) throws {
        let question = resolvedQuestion(preset: preset, customQuestion: customQuestion)
        guard !question.isEmpty else { throw PasswordRecoveryError.questionRequired }

        let normalizedAnswer = SecurityAnswerHasher.normalize(answer)
        guard !normalizedAnswer.isEmpty else { throw PasswordRecoveryError.answerRequired }

        let answerSalt = SecurityAnswerHasher.randomSalt()
        let answerHash = SecurityAnswerHasher.hash(salt: answerSalt, normalizedValue: normalizedAnswer)

        let recoverySalt = SecurityAnswerHasher.randomSalt()
        let recoveryIV = randomIV()
        let recoveryKEK = try KeyGenerator.derivePasswordKeyEncryptionKey(
            password: normalizedAnswer,
            salt: recoverySalt
        )
        let wrappedVMK = try AESCBC.encrypt(data: vmk, key: recoveryKEK, iv: recoveryIV)

        var rescueEmailHash: String?
        if let email = rescueEmail?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty {
            let emailSalt = SecurityAnswerHasher.randomSalt()
            let hash = SecurityAnswerHasher.hash(
                salt: emailSalt,
                normalizedValue: SecurityAnswerHasher.normalizeEmail(email)
            )
            rescueEmailHash = [emailSalt.base64EncodedString(), hash.base64EncodedString()].joined(separator: ":")
        }

        let record = SecurityRecoveryRecord(
            question: question,
            preset: preset == .custom ? .custom : preset,
            answerSalt: answerSalt.base64EncodedString(),
            answerHash: answerHash.base64EncodedString(),
            rescueEmailHash: rescueEmailHash,
            wrappedVMK: wrappedVMK,
            recoverySalt: recoverySalt.base64EncodedString(),
            recoveryIV: recoveryIV.base64EncodedString(),
            vmkDigest: PasswordVaultProtectionHandler.vmkDigest(for: vmk)
        )
        saveRecord(record)
        clearRecoveryLockout()
    }

    func removeRecovery() {
        defaults.removeObject(forKey: storageKey)
        clearRecoveryLockout()
    }

    // MARK: Recovery

    func verifyAnswer(_ answer: String) throws {
        try assertNotLockedOut()
        guard let record = loadRecord() else { throw PasswordRecoveryError.notConfigured }

        let normalized = SecurityAnswerHasher.normalize(answer)
        guard !normalized.isEmpty else { throw PasswordRecoveryError.answerRequired }

        guard let salt = Data(base64Encoded: record.answerSalt) else {
            throw PasswordRecoveryError.invalidAnswer
        }
        let hash = SecurityAnswerHasher.hash(salt: salt, normalizedValue: normalized)
        let expected = Data(base64Encoded: record.answerHash)

        guard hash == expected else {
            registerRecoveryFailure()
            throw PasswordRecoveryError.invalidAnswer
        }
        clearRecoveryLockout()
    }

    func recoverVMK(answer: String) throws -> Data {
        try verifyAnswer(answer)
        guard let record = loadRecord() else { throw PasswordRecoveryError.notConfigured }

        let normalized = SecurityAnswerHasher.normalize(answer)
        guard let recoverySalt = Data(base64Encoded: record.recoverySalt),
              let iv = Data(base64Encoded: record.recoveryIV) else {
            throw PasswordRecoveryError.invalidAnswer
        }

        let kek = try KeyGenerator.derivePasswordKeyEncryptionKey(password: normalized, salt: recoverySalt)
        let vmk = try AESCBC.decrypt(data: record.wrappedVMK, key: kek, iv: iv)
        try PasswordVaultProtectionHandler.validateVMK(vmk, expectedDigest: record.vmkDigest)
        return vmk
    }

    func lockoutRemainingSeconds() -> Int {
        let until = defaults.double(forKey: lockoutUntilKey)
        guard until > 0 else { return 0 }
        return max(0, Int(until - Date().timeIntervalSince1970))
    }

    // MARK: Private

    private func resolvedQuestion(preset: SecurityQuestionPreset, customQuestion: String?) -> String {
        if preset == .custom {
            return (customQuestion ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return preset.label
    }

    private func loadRecord() -> SecurityRecoveryRecord? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(SecurityRecoveryRecord.self, from: data)
    }

    private func saveRecord(_ record: SecurityRecoveryRecord) {
        if let data = try? JSONEncoder().encode(record) {
            defaults.set(data, forKey: storageKey)
        }
    }

    private func assertNotLockedOut() throws {
        let until = defaults.double(forKey: lockoutUntilKey)
        guard until > Date().timeIntervalSince1970 else { return }
        throw PasswordRecoveryError.lockout(until: Date(timeIntervalSince1970: until))
    }

    private func registerRecoveryFailure() {
        let attempts = defaults.integer(forKey: failedAttemptsKey) + 1
        defaults.set(attempts, forKey: failedAttemptsKey)
        if attempts >= maxRecoveryAttempts {
            defaults.set(Date().timeIntervalSince1970 + lockoutSeconds, forKey: lockoutUntilKey)
            defaults.set(0, forKey: failedAttemptsKey)
        }
    }

    private func clearRecoveryLockout() {
        defaults.set(0, forKey: failedAttemptsKey)
        defaults.removeObject(forKey: lockoutUntilKey)
    }

    private func randomIV() -> Data {
        var iv = Data(count: CryptoConstants.ivSize)
        _ = iv.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, CryptoConstants.ivSize, $0.baseAddress!) }
        return iv
    }
}
