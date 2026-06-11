import Foundation
import CryptoKit

/// Legacy (pre-v2) encryption engine compatible with Android `LegacyEncryption.kt`.
/// Uses AES-GCM with SHA-256(password) as the key and password's first 16 bytes as IV.
enum LegacyCryptoEngine {
    /// Decrypt a legacy `.photok` file to plaintext.
    /// - Format: AES-GCM ciphertext with 12-byte nonce prefix (standard CryptoKit layout).
    static func decrypt(data: Data, password: String) throws -> Data {
        let key = sha256Key(password: password)
        let legacyIV = legacyIV(password: password)
        // Android's AES/GCM/NoPadding default tag size is 128 bits (16 bytes); the
        // payload is the full Combined format (nonce(12) + ciphertext + tag(16)).
        // Try 12-byte nonce first; if fails, try 16-byte "legacy" nonce.
        if let result = try? gcmOpen(data: data, key: key, nonce: nil) {
            return result
        }
        // Fallback: explicit 16-byte IV using password chars (matches genLegacyIv).
        let aesCBC = try? AESCBC.decrypt(data: data, key: key, iv: legacyIV)
        if let aesCBC {
            return aesCBC
        }
        throw CryptoError.invalidHeader
    }

    private static func gcmOpen(data: Data, key: Data, nonce: Data?) throws -> Data {
        let symKey = SymmetricKey(data: key)
        let box: AES.GCM.SealedBox
        if let nonceData = nonce {
            let n = try AES.GCM.Nonce(data: nonceData)
            box = try AES.GCM.SealedBox(combined: nonceData + data)
            _ = n
        } else {
            box = try AES.GCM.SealedBox(combined: data)
        }
        return try AES.GCM.open(box, using: symKey)
    }

    private static func sha256Key(password: String) -> Data {
        var hasher = SHA256()
        hasher.update(data: Data(password.utf8))
        return Data(hasher.finalize())
    }

    private static func legacyIV(password: String) -> Data {
        var iv = Data(count: 16)
        let chars = Array(password.utf8.prefix(16))
        for (i, byte) in chars.enumerated() {
            iv[i] = byte
        }
        return iv
    }
}
