import Foundation

/// Short JSON handshake exchanged over MultipeerConnectivity before SNAP frames.
struct NativeHandshake: Codable, Equatable {
    var magic: String = "SNAP-HELLO"
    var proto: Int = 1
    var ephemeralPub: String

    static let wirePrefix = Data("SNAP-HELLO".utf8)

    func encoded() throws -> Data {
        try JSONEncoder().encode(self)
    }

    static func decodeIfHandshake(_ data: Data) -> NativeHandshake? {
        guard let first = data.first, first == UInt8(ascii: "{") else { return nil }
        return try? JSONDecoder().decode(NativeHandshake.self, from: data)
    }
}
