import CryptoKit
import Foundation

/// Strategy-agnostic SNAP file send pipeline (used by the native transport).
enum SnapFileSender {
    static func sendFile(
        send: (Data) throws -> Void,
        url: URL,
        fileName: String,
        mimeType: String,
        sessionKey: SymmetricKey,
        fileId: UUID = UUID(),
        waitForAck: ((UUID, Int) async throws -> Void)? = nil,
        progress: @escaping (Int64, Int64) -> Void
    ) async throws {
        let fileData = try Data(contentsOf: url)
        let chunkSize = SnapTransferProtocol.defaultChunkSize
        let chunkCount = max(1, Int(ceil(Double(fileData.count) / Double(chunkSize))))
        let sha = TransferSessionCrypto.sha256Hex(fileData)

        let begin = SnapFileBeginMeta(
            fileId: fileId.uuidString,
            fileName: fileName,
            mimeType: mimeType,
            totalSize: Int64(fileData.count),
            chunkCount: chunkCount,
            sha256: sha
        )
        try send(try SnapTransferProtocol.encodeFileBegin(begin))

        var offset = 0
        var index = 0
        while offset < fileData.count {
            let end = min(offset + chunkSize, fileData.count)
            let chunk = fileData.subdata(in: offset..<end)
            let cipher = try TransferSessionCrypto.encrypt(chunk, key: sessionKey)
            try send(SnapTransferProtocol.encodeFileChunk(fileId: fileId, chunkIndex: index, ciphertext: cipher))
            if let waitForAck {
                try await waitForAck(fileId, index)
            } else {
                try await Task.sleep(nanoseconds: 2_000_000)
            }
            offset = end
            index += 1
            progress(Int64(offset), Int64(fileData.count))
        }

        try send(SnapTransferProtocol.encodeFileEnd(fileId: fileId, sha256: sha))
    }
}