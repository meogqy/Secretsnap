import Foundation
import CommonCrypto

enum EncryptionVersion: UInt8 {
    case one = 0x01
    case two = 0x02
}

enum CryptoConstants {
    static let ivSize = 16
    static let saltSize = 16
    static let kekIterations = 100_000
    static let kekKeySize = 256
    static let cryptExtension = ".crypt"
    static let thumbnailExtension = ".crypt.tn"
    static let videoPreviewExtension = ".crypt.vp"
}

enum AESCBC {
    static func encrypt(data: Data, key: Data, iv: Data) throws -> Data {
        try crypt(input: data, key: key, iv: iv, operation: CCOperation(kCCEncrypt))
    }

    static func decrypt(data: Data, key: Data, iv: Data) throws -> Data {
        try crypt(input: data, key: key, iv: iv, operation: CCOperation(kCCDecrypt))
    }

    private static func crypt(input: Data, key: Data, iv: Data, operation: CCOperation) throws -> Data {
        let bufferSize = input.count + kCCBlockSizeAES128
        var output = Data(count: bufferSize)
        var outLength = 0

        let status = output.withUnsafeMutableBytes { outputBytes in
            input.withUnsafeBytes { inputBytes in
                key.withUnsafeBytes { keyBytes in
                    iv.withUnsafeBytes { ivBytes in
                        CCCrypt(
                            operation,
                            CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(kCCOptionPKCS7Padding),
                            keyBytes.baseAddress, key.count,
                            ivBytes.baseAddress,
                            inputBytes.baseAddress, input.count,
                            outputBytes.baseAddress, bufferSize,
                            &outLength
                        )
                    }
                }
            }
        }

        guard status == kCCSuccess else {
            throw CryptoError.encryptionFailed(status)
        }

        output.count = outLength
        return output
    }
}

enum CryptoError: LocalizedError {
    case encryptionFailed(CCCryptorStatus)
    case invalidHeader
    case invalidPassword
    case sessionRequired
    case unsupportedVersion
    case keyDerivationFailed
    case passwordSameAsPrimary
    /// Another `evaluatePolicy` is already in flight for this process.
    case biometricAlreadyInFlight

    var errorDescription: String? {
        switch self {
        case .encryptionFailed: return L10n.encryptionFailed
        case .invalidHeader: return L10n.invalidHeader
        case .invalidPassword: return L10n.invalidPassword
        case .sessionRequired: return L10n.sessionRequired
        case .unsupportedVersion: return L10n.unsupportedVersion
        case .keyDerivationFailed: return L10n.keyDerivationFailed
        case .passwordSameAsPrimary: return L10n.decoyPasswordSameAsPrimary
        case .biometricAlreadyInFlight: return nil
        }
    }
}

struct KeyGenerator {
    static func generateVaultMasterKey() -> Data {
        var bytes = Data(count: 32)
        _ = bytes.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!) }
        return bytes
    }

    static func derivePasswordKeyEncryptionKey(password: String, salt: Data) throws -> Data {
        var derived = Data(count: 32)
        let passwordData = Data(password.utf8)
        let status = derived.withUnsafeMutableBytes { derivedBytes in
            salt.withUnsafeBytes { saltBytes in
                passwordData.withUnsafeBytes { passwordBytes in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        passwordBytes.baseAddress?.assumingMemoryBound(to: Int8.self),
                        passwordData.count,
                        saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        UInt32(CryptoConstants.kekIterations),
                        derivedBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        32
                    )
                }
            }
        }
        guard status == kCCSuccess else { throw CryptoError.keyDerivationFailed }
        return derived
    }
}

final class CbcCryptoEngine {
    func encryptData(_ data: Data, vmk: Data) throws -> Data {
        var iv = Data(count: CryptoConstants.ivSize)
        _ = iv.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, CryptoConstants.ivSize, $0.baseAddress!) }
        var result = Data([EncryptionVersion.two.rawValue])
        result.append(iv)
        result.append(try AESCBC.encrypt(data: data, key: vmk, iv: iv))
        return result
    }

    func decryptToData(from encryptedData: Data, vmk: Data) throws -> Data {
        guard encryptedData.count > 1 + CryptoConstants.ivSize else { throw CryptoError.invalidHeader }
        guard let version = EncryptionVersion(rawValue: encryptedData[0]) else {
            throw CryptoError.unsupportedVersion
        }

        let ivStart: Int
        switch version {
        case .one: ivStart = 1 + CryptoConstants.saltSize
        case .two: ivStart = 1
        }

        let iv = encryptedData.subdata(in: ivStart ..< ivStart + CryptoConstants.ivSize)
        let ciphertext = encryptedData.subdata(in: ivStart + CryptoConstants.ivSize ..< encryptedData.count)
        return try AESCBC.decrypt(data: ciphertext, key: vmk, iv: iv)
    }
}
