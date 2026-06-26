import XCTest
@testable import SecretSnap

final class SnapTransferProtocolTests: XCTestCase {
    func testFileChunkRoundTrip() throws {
        let fileId = UUID()
        let cipher = Data(repeating: 0xAB, count: 128)
        let encoded = SnapTransferProtocol.encodeFileChunk(
            fileId: fileId,
            chunkIndex: 3,
            ciphertext: cipher
        )
        let frame = try SnapTransferProtocol.decodeFrame(encoded)
        XCTAssertEqual(frame.type, .fileChunk)
        XCTAssertEqual(frame.sequence, 3)

        let chunk = try SnapTransferProtocol.parseFileChunk(frame.payload)
        XCTAssertEqual(chunk.fileId, fileId)
        XCTAssertEqual(chunk.chunkIndex, 3)
        XCTAssertEqual(chunk.ciphertext, cipher)
    }

    func testFileBeginRoundTrip() throws {
        let meta = SnapFileBeginMeta(
            fileId: UUID().uuidString,
            fileName: "photo.jpg",
            mimeType: "image/jpeg",
            totalSize: 4096,
            chunkCount: 2,
            sha256: String(repeating: "a", count: 64)
        )
        let encoded = try SnapTransferProtocol.encodeFileBegin(meta)
        let frame = try SnapTransferProtocol.decodeFrame(encoded)
        XCTAssertEqual(frame.type, .fileBegin)

        let decoded = try SnapTransferProtocol.parseFileBegin(frame.payload)
        XCTAssertEqual(decoded.fileId, meta.fileId)
        XCTAssertEqual(decoded.fileName, meta.fileName)
        XCTAssertEqual(decoded.chunkCount, meta.chunkCount)
    }

    func testSessionCompletePayload() {
        let encoded = SnapTransferProtocol.encodeSessionComplete(totalFiles: 3)
        let frame = try? SnapTransferProtocol.decodeFrame(encoded)
        XCTAssertEqual(frame?.type, .abort)
        XCTAssertEqual(SnapTransferProtocol.parseSessionComplete(frame!.payload), 3)
    }

    func testAckRoundTrip() throws {
        let fileId = UUID()
        let encoded = SnapTransferProtocol.encodeAck(fileId: fileId, chunkIndex: 7)
        let frame = try SnapTransferProtocol.decodeFrame(encoded)
        XCTAssertEqual(frame.type, .ack)

        let ack = try SnapTransferProtocol.parseAck(frame.payload)
        XCTAssertEqual(ack.fileId, fileId)
        XCTAssertEqual(ack.chunkIndex, 7)
    }
}
