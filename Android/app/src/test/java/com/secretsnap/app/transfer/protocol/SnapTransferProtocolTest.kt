/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.protocol

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Test
import com.secretsnap.app.transfer.fixtures.SnapGoldenVectors
import java.util.UUID

class SnapTransferProtocolTest {
    @Test
    fun fileChunkRoundTrip() {
        val fileId = UUID.randomUUID()
        val cipher = ByteArray(128) { 0xAB.toByte() }
        val encoded = SnapTransferProtocol.encodeFileChunk(fileId, 3, cipher)
        val frame = SnapTransferProtocol.decodeFrame(encoded)
        assertEquals(SnapFrameType.FILE_CHUNK, frame.type)
        assertEquals(3, frame.sequence)

        val chunk = SnapTransferProtocol.parseFileChunk(frame.payload)
        assertEquals(fileId, chunk.fileId)
        assertEquals(3, chunk.chunkIndex)
        assertArrayEquals(cipher, chunk.ciphertext)
    }

    @Test
    fun fileBeginRoundTrip() {
        val meta = FileBeginMeta(
            fileId = UUID.randomUUID().toString(),
            fileName = "photo.jpg",
            mimeType = "image/jpeg",
            totalSize = 4096,
            chunkCount = 2,
            sha256 = "a".repeat(64),
        )
        val encoded = SnapTransferProtocol.encodeFileBegin(meta)
        val frame = SnapTransferProtocol.decodeFrame(encoded)
        assertEquals(SnapFrameType.FILE_BEGIN, frame.type)

        val decoded = SnapTransferProtocol.parseFileBegin(frame.payload)
        assertEquals(meta.fileId, decoded.fileId)
        assertEquals(meta.fileName, decoded.fileName)
        assertEquals(meta.chunkCount, decoded.chunkCount)
    }

    @Test
    fun sessionCompletePayload() {
        val encoded = SnapTransferProtocol.encodeSessionComplete(3)
        val frame = SnapTransferProtocol.decodeFrame(encoded)
        assertEquals(SnapFrameType.ABORT, frame.type)
        assertEquals(3, SnapTransferProtocol.parseSessionComplete(frame.payload))
    }

    @Test
    fun ackRoundTrip() {
        val fileId = UUID.randomUUID()
        val encoded = SnapTransferProtocol.encodeAck(fileId, 7)
        val frame = SnapTransferProtocol.decodeFrame(encoded)
        assertEquals(SnapFrameType.ACK, frame.type)

        val ack = SnapTransferProtocol.parseAck(frame.payload)
        assertEquals(fileId, ack.fileId)
        assertEquals(7, ack.chunkIndex)
    }

    @Test
    fun goldenAckFrameCrossPlatformFixture() {
        val bytes = SnapGoldenVectors.ACK_FRAME_HEX.chunked(2)
            .map { it.toInt(16).toByte() }
            .toByteArray()
        val frame = SnapTransferProtocol.decodeFrame(bytes)
        assertEquals(SnapFrameType.ACK, frame.type)
        assertEquals(7, frame.sequence)

        val ack = SnapTransferProtocol.parseAck(frame.payload)
        assertEquals(SnapGoldenVectors.ACK_FILE_ID, ack.fileId)
        assertEquals(SnapGoldenVectors.ACK_CHUNK_INDEX, ack.chunkIndex)
    }

    @Test
    fun goldenFileBeginFrameCrossPlatformFixture() {
        val bytes = SnapGoldenVectors.FILE_BEGIN_FRAME_HEX.chunked(2)
            .map { it.toInt(16).toByte() }
            .toByteArray()
        val frame = SnapTransferProtocol.decodeFrame(bytes)
        assertEquals(SnapFrameType.FILE_BEGIN, frame.type)
        assertEquals(0, frame.sequence)

        val meta = SnapTransferProtocol.parseFileBegin(frame.payload)
        assertEquals(SnapGoldenVectors.FILE_BEGIN_FILE_ID.toString(), meta.fileId)
        assertEquals(SnapGoldenVectors.FILE_BEGIN_FILE_NAME, meta.fileName)
        assertEquals(SnapGoldenVectors.FILE_BEGIN_MIME_TYPE, meta.mimeType)
        assertEquals(SnapGoldenVectors.FILE_BEGIN_TOTAL_SIZE, meta.totalSize)
        assertEquals(SnapGoldenVectors.FILE_BEGIN_CHUNK_COUNT, meta.chunkCount)
        assertEquals(SnapGoldenVectors.FILE_BEGIN_SHA256, meta.sha256)
    }

    @Test
    fun fileBeginEncoderMatchesGoldenFixture() {
        val meta = FileBeginMeta(
            fileId = SnapGoldenVectors.FILE_BEGIN_FILE_ID.toString(),
            fileName = SnapGoldenVectors.FILE_BEGIN_FILE_NAME,
            mimeType = SnapGoldenVectors.FILE_BEGIN_MIME_TYPE,
            totalSize = SnapGoldenVectors.FILE_BEGIN_TOTAL_SIZE,
            chunkCount = SnapGoldenVectors.FILE_BEGIN_CHUNK_COUNT,
            sha256 = SnapGoldenVectors.FILE_BEGIN_SHA256,
        )
        val encoded = SnapTransferProtocol.encodeFileBegin(meta)
        val expected = SnapGoldenVectors.FILE_BEGIN_FRAME_HEX.chunked(2)
            .map { it.toInt(16).toByte() }
            .toByteArray()
        assertArrayEquals(expected, encoded)
    }
}
