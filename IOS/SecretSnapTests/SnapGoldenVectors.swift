import Foundation

/// Reusable crypto fixtures for iOS-only transfer tests.
enum SnapGoldenVectors {
    /// Precomputed ECDH shared secret (alice × bob test keys).
    static let ecdhSharedSecretHex =
        "84609dc94dc869605b006d27c87b91c4114f78742dbcb09467ede14892d714af"

    /// HKDF output for `ecdhSharedSecretHex` with info "secretsnap-transfer-v1".
    static let sessionKeyHex =
        "d7a9d9a77739732a059e87744a9b604d409d325da87f6e058695a330bdeb8330"

    static var ecdhSharedSecret: Data { Data(hexString: ecdhSharedSecretHex) }
    static var sessionKeyData: Data { Data(hexString: sessionKeyHex) }
}

private extension Data {
    init(hexString: String) {
        self = stride(from: 0, to: hexString.count, by: 2).compactMap { offset in
            let start = hexString.index(hexString.startIndex, offsetBy: offset)
            let end = hexString.index(start, offsetBy: 2)
            return UInt8(hexString[start..<end], radix: 16)
        }.reduce(into: Data()) { $0.append($1) }
    }
}