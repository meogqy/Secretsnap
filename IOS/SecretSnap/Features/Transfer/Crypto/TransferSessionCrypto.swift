import CryptoKit
import Foundation
import Security

/// Ephemeral ECDH (P-256) session keys shared via QR signaling bundles.
enum TransferSessionCrypto {
    private static let hkdfInfo = "secretsnap-transfer-v1"

    static func generateEphemeralKeyPair() throws -> (publicKeyBase64: String, privateKey: SecKey) {
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: 256,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: false,
            ],
        ]
        var error: Unmanaged<CFError>?
        guard let privateKey = SecKeyCreateRandomKey(attributes as CFDictionary, &error) else {
            throw error?.takeRetainedValue() ?? SnapTransferError.transferFailed("Key generation failed")
        }
        guard let publicKey = SecKeyCopyPublicKey(privateKey),
              let pubData = SecKeyCopyExternalRepresentation(publicKey, &error) as Data? else {
            throw error?.takeRetainedValue() ?? SnapTransferError.transferFailed("Public key export failed")
        }
        return (pubData.base64EncodedString(), privateKey)
    }

    static func publicKeyBase64(from privateKey: SecKey) throws -> String {
        guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
            throw SnapTransferError.transferFailed("Public key unavailable")
        }
        var error: Unmanaged<CFError>?
        guard let pubData = SecKeyCopyExternalRepresentation(publicKey, &error) as Data? else {
            throw error?.takeRetainedValue() ?? SnapTransferError.transferFailed("Public key export failed")
        }
        return pubData.base64EncodedString()
    }

    static func deriveSessionKey(peerPublicKeyBase64: String, privateKey: SecKey) throws -> SymmetricKey {
        guard let peerData = Data(base64Encoded: peerPublicKeyBase64) else {
            throw SnapTransferError.transferFailed("Invalid peer public key")
        }
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeyClass as String: kSecAttrKeyClassPublic,
            kSecAttrKeySizeInBits as String: 256,
        ]
        var error: Unmanaged<CFError>?
        guard let peerKey = SecKeyCreateWithData(peerData as CFData, attributes as CFDictionary, &error) else {
            throw error?.takeRetainedValue() ?? SnapTransferError.transferFailed("Peer key import failed")
        }
        guard let secret = SecKeyCopyKeyExchangeResult(
            privateKey,
            .ecdhKeyExchangeStandard,
            peerKey,
            [:] as CFDictionary,
            &error
        ) as Data? else {
            throw error?.takeRetainedValue() ?? SnapTransferError.transferFailed("ECDH failed")
        }
        let prk = SHA256.hash(data: secret)
        var input = Data(prk)
        input.append(Data(Self.hkdfInfo.utf8))
        input.append(0x01)
        let okm = SHA256.hash(data: input)
        return SymmetricKey(data: Data(okm.prefix(32)))
    }

    static func encrypt(_ plaintext: Data, key: SymmetricKey) throws -> Data {
        let sealed = try AES.GCM.seal(plaintext, using: key)
        guard let combined = sealed.combined else {
            throw SnapTransferError.transferFailed("Encryption failed")
        }
        return combined
    }

    static func decrypt(_ payload: Data, key: SymmetricKey) throws -> Data {
        let box = try AES.GCM.SealedBox(combined: payload)
        return try AES.GCM.open(box, using: key)
    }

    static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
