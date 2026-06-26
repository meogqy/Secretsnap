import Foundation

// MARK: - Wire format (big-endian)
//
//  Offset  Size  Field
//  0       4     magic = "SNAP" (ASCII)
//  4       1     type  (UInt8)
//  5       4     sequence (UInt32 BE)
//  9       4     payloadLength (UInt32 BE)
//  13      N     payload
//
//  FILE_BEGIN payload: UTF-8 JSON (FileBeginMeta)
//  FILE_CHUNK payload: [fileId 16B][chunkIndex 4B BE][ciphertext...]
//  FILE_END   payload: [fileId 16B][sha256 64B UTF-8, zero-padded]
//  ACK        payload: [fileId 16B][chunkIndex 4B BE]
//  ABORT      payload: UTF-8 reason (optional)

enum SnapFrameType: UInt8 {
    case fileBegin = 0x01
    case fileChunk = 0x02
    case fileEnd = 0x03
    case ack = 0x04
    case abort = 0x05
}

enum SnapProtocolError: LocalizedError, Equatable {
    case frameTooShort
    case invalidMagic
    case truncatedPayload
    case unknownFrameType(UInt8)
    case invalidPayload(String)

    var errorDescription: String? {
        switch self {
        case .frameTooShort: return "SNAP frame too short"
        case .invalidMagic: return "Invalid SNAP magic"
        case .truncatedPayload: return "Truncated SNAP frame"
        case .unknownFrameType(let type): return "Unknown SNAP frame type: 0x\(String(type, radix: 16))"
        case .invalidPayload(let reason): return reason
        }
    }
}

/// Raw SNAP frame after header parsing.
struct SnapFrame: Equatable {
    let type: SnapFrameType
    let sequence: UInt32
    let payload: Data

    init(type: SnapFrameType, sequence: UInt32, payload: Data) {
        self.type = type
        self.sequence = sequence
        self.payload = payload
    }

    init(typeCode: UInt8, sequence: UInt32, payload: Data) throws {
        guard let type = SnapFrameType(rawValue: typeCode) else {
            throw SnapProtocolError.unknownFrameType(typeCode)
        }
        self.type = type
        self.sequence = sequence
        self.payload = payload
    }
}

struct SnapFileBeginMeta: Codable, Equatable {
    var fileId: String
    var fileName: String
    var mimeType: String
    var totalSize: Int64
    var chunkCount: Int
    var sha256: String
}

struct SnapChunkPayload: Equatable {
    let fileId: UUID
    let chunkIndex: Int
    let ciphertext: Data
}

struct SnapAckPayload: Equatable {
    let fileId: UUID
    let chunkIndex: Int
}

struct SnapFileEndPayload: Equatable {
    let fileId: UUID
    let sha256: String
}

/// Unified SNAP frame encoder/decoder. Transport-agnostic.
protocol SnapFrameCodec {
    func encode(_ frame: SnapFrame) -> Data
    func decode(_ bytes: Data) throws -> SnapFrame
}

/// Default SNAP codec implementation.
enum SnapTransferProtocol: SnapFrameCodec {
    static let magic = "SNAP"
    static let headerSize = 13
    static let defaultChunkSize = 32 * 1024
    static let uuidByteCount = 16
    static let sha256FieldLength = 64

    // MARK: SnapFrameCodec

    func encode(_ frame: SnapFrame) -> Data {
        Self.encodeFrame(type: frame.type, sequence: frame.sequence, payload: frame.payload)
    }

    func decode(_ bytes: Data) throws -> SnapFrame {
        try Self.decodeFrame(bytes)
    }

    // MARK: Typed encoders

    static func encodeFileBegin(_ meta: SnapFileBeginMeta) throws -> Data {
        let json = try JSONEncoder().encode(meta)
        return encodeFrame(type: .fileBegin, sequence: 0, payload: json)
    }

    static func encodeFileChunk(_ chunk: SnapChunkPayload) -> Data {
        var payload = Data(capacity: uuidByteCount + 4 + chunk.ciphertext.count)
        payload.append(uuidBytes(chunk.fileId))
        payload.append(bigEndianUInt32(UInt32(chunk.chunkIndex)))
        payload.append(chunk.ciphertext)
        return encodeFrame(type: .fileChunk, sequence: UInt32(chunk.chunkIndex), payload: payload)
    }

    static func encodeFileEnd(_ end: SnapFileEndPayload) -> Data {
        var hashField = Data(end.sha256.utf8)
        if hashField.count < sha256FieldLength {
            hashField.append(Data(repeating: 0, count: sha256FieldLength - hashField.count))
        }
        var payload = Data(capacity: uuidByteCount + sha256FieldLength)
        payload.append(uuidBytes(end.fileId))
        payload.append(hashField.prefix(sha256FieldLength))
        return encodeFrame(type: .fileEnd, sequence: 0, payload: payload)
    }

    static func encodeAck(_ ack: SnapAckPayload) -> Data {
        var payload = Data(capacity: uuidByteCount + 4)
        payload.append(uuidBytes(ack.fileId))
        payload.append(bigEndianUInt32(UInt32(ack.chunkIndex)))
        return encodeFrame(type: .ack, sequence: UInt32(ack.chunkIndex), payload: payload)
    }

    static let sessionCompleteReason = "session-complete"

    static func encodeSessionComplete(totalFiles: Int) -> Data {
        let reason = "\(sessionCompleteReason):\(totalFiles)"
        return encodeFrame(type: .abort, sequence: 0, payload: Data(reason.utf8))
    }

    static func parseSessionComplete(_ payload: Data) -> Int? {
        guard let reason = String(data: payload, encoding: .utf8),
              reason.hasPrefix(sessionCompleteReason) else { return nil }
        let parts = reason.split(separator: ":", maxSplits: 1)
        guard parts.count == 2, let count = Int(parts[1]) else { return nil }
        return count
    }

    // MARK: Typed decoders

    static func parseFileBegin(_ payload: Data) throws -> SnapFileBeginMeta {
        try JSONDecoder().decode(SnapFileBeginMeta.self, from: payload)
    }

    static func parseFileChunk(_ payload: Data) throws -> SnapChunkPayload {
        guard payload.count >= uuidByteCount + 4 else {
            throw SnapProtocolError.invalidPayload("FILE_CHUNK payload too short")
        }
        guard let fileId = uuid(from: payload.prefix(uuidByteCount)) else {
            throw SnapProtocolError.invalidPayload("Invalid fileId in FILE_CHUNK")
        }
        let index = Int(readUInt32(payload, offset: uuidByteCount))
        let cipher = payload.subdata(in: (uuidByteCount + 4)..<payload.count)
        return SnapChunkPayload(fileId: fileId, chunkIndex: index, ciphertext: cipher)
    }

    static func parseFileEnd(_ payload: Data) throws -> SnapFileEndPayload {
        guard payload.count >= uuidByteCount + sha256FieldLength else {
            throw SnapProtocolError.invalidPayload("FILE_END payload too short")
        }
        guard let fileId = uuid(from: payload.prefix(uuidByteCount)) else {
            throw SnapProtocolError.invalidPayload("Invalid fileId in FILE_END")
        }
        let hashBytes = payload.subdata(in: uuidByteCount..<(uuidByteCount + sha256FieldLength))
        let sha = String(bytes: hashBytes.prefix(while: { $0 != 0 }), encoding: .utf8) ?? ""
        return SnapFileEndPayload(fileId: fileId, sha256: sha)
    }

    static func parseAck(_ payload: Data) throws -> SnapAckPayload {
        guard payload.count >= uuidByteCount + 4 else {
            throw SnapProtocolError.invalidPayload("ACK payload too short")
        }
        guard let fileId = uuid(from: payload.prefix(uuidByteCount)) else {
            throw SnapProtocolError.invalidPayload("Invalid fileId in ACK")
        }
        let index = Int(readUInt32(payload, offset: uuidByteCount))
        return SnapAckPayload(fileId: fileId, chunkIndex: index)
    }

    // MARK: Core frame codec

    static func decodeFrame(_ bytes: Data) throws -> SnapFrame {
        guard bytes.count >= headerSize else { throw SnapProtocolError.frameTooShort }
        guard String(data: bytes.prefix(4), encoding: .ascii) == magic else {
            throw SnapProtocolError.invalidMagic
        }
        let typeCode = bytes[4]
        let sequence = readUInt32(bytes, offset: 5)
        let length = Int(readUInt32(bytes, offset: 9))
        let end = headerSize + length
        guard bytes.count >= end else { throw SnapProtocolError.truncatedPayload }
        let payload = bytes.subdata(in: headerSize..<end)
        return try SnapFrame(typeCode: typeCode, sequence: sequence, payload: payload)
    }

    private static func encodeFrame(type: SnapFrameType, sequence: UInt32, payload: Data) -> Data {
        var buffer = Data(capacity: headerSize + payload.count)
        buffer.append(contentsOf: magic.utf8)
        buffer.append(type.rawValue)
        buffer.append(bigEndianUInt32(sequence))
        buffer.append(bigEndianUInt32(UInt32(payload.count)))
        buffer.append(payload)
        return buffer
    }

    // MARK: UUID (RFC 4122 byte order)

    static func uuidBytes(_ id: UUID) -> Data {
        var uuid = id.uuid
        return withUnsafeBytes(of: &uuid) { Data($0) }
    }

    static func uuid(from bytes: Data) -> UUID? {
        guard bytes.count >= uuidByteCount else { return nil }
        var tuple = uuid_t(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        _ = withUnsafeMutableBytes(of: &tuple) { dest in
            bytes.prefix(uuidByteCount).copyBytes(to: dest)
        }
        return UUID(uuid: tuple)
    }

    // MARK: Big-endian primitives

    private static func bigEndianUInt32(_ value: UInt32) -> Data {
        withUnsafeBytes(of: value.bigEndian) { Data($0) }
    }

    private static func readUInt32(_ bytes: Data, offset: Int) -> UInt32 {
        bytes.subdata(in: offset..<(offset + 4)).withUnsafeBytes {
            $0.load(as: UInt32.self).bigEndian
        }
    }
}

// MARK: - Progress from ACK frames

struct SnapTransferProgress: Equatable {
    let acknowledgedChunks: Int
    let totalChunks: Int

    var fraction: Double {
        totalChunks > 0 ? Double(acknowledgedChunks) / Double(totalChunks) : 0
    }
}

/// Tracks receiver-side ACK progress for UI binding.
final class SnapChunkAssembler {
    private var metas: [UUID: SnapFileBeginMeta] = [:]
    private var chunks: [UUID: [Int: Data]] = [:]
    private var ackedChunks: [UUID: Set<Int>] = [:]

    func onFileBegin(_ meta: SnapFileBeginMeta) {
        guard let id = UUID(uuidString: meta.fileId) else { return }
        metas[id] = meta
        chunks[id] = [:]
        ackedChunks[id] = []
    }

    func onChunk(fileId: UUID, chunkIndex: Int, ciphertext: Data) {
        chunks[fileId, default: [:]][chunkIndex] = ciphertext
    }

    func onAck(fileId: UUID, chunkIndex: Int) {
        ackedChunks[fileId, default: []].insert(chunkIndex)
    }

    func progress(fileId: UUID) -> SnapTransferProgress? {
        guard let meta = metas[fileId] else { return nil }
        let acked = ackedChunks[fileId]?.count ?? 0
        return SnapTransferProgress(acknowledgedChunks: acked, totalChunks: meta.chunkCount)
    }

    func isComplete(fileId: UUID) -> Bool {
        guard let meta = metas[fileId], let map = chunks[fileId] else { return false }
        return map.count == meta.chunkCount
    }

    func orderedCiphertext(fileId: UUID) -> [Data]? {
        guard let meta = metas[fileId], let map = chunks[fileId], map.count == meta.chunkCount else { return nil }
        return (0..<meta.chunkCount).compactMap { map[$0] }
    }

    func meta(fileId: UUID) -> SnapFileBeginMeta? { metas[fileId] }

    func receivedChunkCount(fileId: UUID) -> Int { chunks[fileId]?.count ?? 0 }

    func clear(fileId: UUID) {
        metas.removeValue(forKey: fileId)
        chunks.removeValue(forKey: fileId)
        ackedChunks.removeValue(forKey: fileId)
    }
}

// MARK: - Backward-compatible aliases

extension SnapTransferProtocol {
    typealias FileBeginMeta = SnapFileBeginMeta

    static let typeFileBegin = SnapFrameType.fileBegin.rawValue
    static let typeFileChunk = SnapFrameType.fileChunk.rawValue
    static let typeFileEnd = SnapFrameType.fileEnd.rawValue
    static let typeAck = SnapFrameType.ack.rawValue
    static let typeAbort = SnapFrameType.abort.rawValue

    static func encodeFileChunk(fileId: UUID, chunkIndex: Int, ciphertext: Data) -> Data {
        encodeFileChunk(SnapChunkPayload(fileId: fileId, chunkIndex: chunkIndex, ciphertext: ciphertext))
    }

    static func encodeFileEnd(fileId: UUID, sha256: String) -> Data {
        encodeFileEnd(SnapFileEndPayload(fileId: fileId, sha256: sha256))
    }

    static func encodeAck(fileId: UUID, chunkIndex: Int) -> Data {
        encodeAck(SnapAckPayload(fileId: fileId, chunkIndex: chunkIndex))
    }

    static func encodeFrame(_ frame: SnapFrame) -> Data {
        encodeFrame(type: frame.type, sequence: frame.sequence, payload: frame.payload)
    }
}
