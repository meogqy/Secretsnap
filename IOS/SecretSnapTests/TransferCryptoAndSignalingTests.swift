import CryptoKit
import XCTest
@testable import SecretSnap

final class TransferSessionCryptoTests: XCTestCase {
    func testEcdhProducesMatchingSessionKeys() throws {
        let alice = try TransferSessionCrypto.generateEphemeralKeyPair()
        let bob = try TransferSessionCrypto.generateEphemeralKeyPair()

        let aliceKey = try TransferSessionCrypto.deriveSessionKey(
            peerPublicKeyBase64: bob.publicKeyBase64,
            privateKey: alice.privateKey
        )
        let bobKey = try TransferSessionCrypto.deriveSessionKey(
            peerPublicKeyBase64: alice.publicKeyBase64,
            privateKey: bob.privateKey
        )

        XCTAssertEqual(aliceKey, bobKey)
    }

    func testEncryptDecryptRoundTrip() throws {
        let alice = try TransferSessionCrypto.generateEphemeralKeyPair()
        let bob = try TransferSessionCrypto.generateEphemeralKeyPair()
        let sessionKey = try TransferSessionCrypto.deriveSessionKey(
            peerPublicKeyBase64: bob.publicKeyBase64,
            privateKey: alice.privateKey
        )

        let plaintext = Data("SecretSnap transfer payload".utf8)
        let ciphertext = try TransferSessionCrypto.encrypt(plaintext, key: sessionKey)
        let decrypted = try TransferSessionCrypto.decrypt(ciphertext, key: sessionKey)

        XCTAssertEqual(decrypted, plaintext)
    }

    func testHkdfGoldenVectorMatchesFixture() {
        let prk = SHA256.hash(data: SnapGoldenVectors.ecdhSharedSecret)
        var input = Data(prk)
        input.append(Data("secretsnap-transfer-v1".utf8))
        input.append(0x01)
        let derived = Data(SHA256.hash(data: input).prefix(32))
        XCTAssertEqual(derived, SnapGoldenVectors.sessionKeyData)
    }
}