/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.protocol

import com.google.gson.Gson
import timber.log.Timber
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.UUID

/**
 * Wire format (cross-platform, big-endian):
 *
 * ```
 * Offset  Size  Field
 * 0       4     magic = "SNAP" (ASCII)
 * 4       1     type  (UInt8)
 * 5       4     sequence (UInt32 BE)
 * 9       4     payloadLength (UInt32 BE)
 * 13      N     payload
 * ```
 *
 * FILE_BEGIN payload: UTF-8 JSON (FileBeginMeta)
 * FILE_CHUNK payload: [fileId 16B][chunkIndex 4B BE][ciphertext...]
 * FILE_END   payload: [fileId 16B][sha256 64B UTF-8, zero-padded]
 * ACK        payload: [fileId 16B][chunkIndex 4B BE]
 */
enum class SnapFrameType(val code: Byte) {
    FILE_BEGIN(0x01),
    FILE_CHUNK(0x02),
    FILE_END(0x03),
    ACK(0x04),
    ABORT(0x05),
    /**
     * Application-layer heartbeat — sender emits this when no business frame
     * has been sent for [ProtocolEnvelope.PING_INTERVAL_MS]. Payload carries
     * the sender's monotonic clock value; receiver replies with
     * [HEARTBEAT_ACK] echoing the same timestamp.
     *
     * Required because MIUI/EMUI/ColorOS may freeze the underlying socket
     * for 30+ seconds in background while the OS keeps the connection
     * half-open. A TCP keep-alive cannot distinguish "frozen" from "alive".
     */
    HEARTBEAT(0x10),
    /**
     * Echo of [HEARTBEAT]. If two consecutive PINGs pass without a matching
     * PONG within [ProtocolEnvelope.PING_TIMEOUT_MS], the connection is
     * considered lost and the transfer must be aborted.
     */
    HEARTBEAT_ACK(0x11),
    /**
     * Clean session shutdown initiated by either side (e.g. user cancelled
     * on the receiver, or the sender completed all files). Payload is a
     * UTF-8 string describing the reason.
     */
    SESSION_END(0x12),
    ;

    companion object {
        fun fromCode(code: Byte): SnapFrameType =
            entries.firstOrNull { it.code == code }
                ?: throw SnapProtocolException.UnknownFrameType(code)
    }
}

sealed class SnapProtocolException(message: String) : Exception(message) {
    class FrameTooShort : SnapProtocolException("SNAP frame too short")
    class InvalidMagic : SnapProtocolException("Invalid SNAP magic")
    class TruncatedPayload : SnapProtocolException("Truncated SNAP frame")
    class UnknownFrameType(val type: Byte) : SnapProtocolException("Unknown SNAP frame type: 0x${type.toUByte().toString(16)}")
    class InvalidPayload(reason: String) : SnapProtocolException(reason)
}

data class SnapFrame(
    val type: SnapFrameType,
    val sequence: Int,
    val payload: ByteArray,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is SnapFrame) return false
        return type == other.type && sequence == other.sequence && payload.contentEquals(other.payload)
    }

    override fun hashCode(): Int {
        var result = type.hashCode()
        result = 31 * result + sequence
        result = 31 * result + payload.contentHashCode()
        return result
    }
}

data class FileBeginMeta(
    val fileId: String,
    val fileName: String,
    val mimeType: String,
    val totalSize: Long,
    val chunkCount: Int,
    val sha256: String,
)

data class ChunkPayload(
    val fileId: UUID,
    val chunkIndex: Int,
    val ciphertext: ByteArray,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is ChunkPayload) return false
        return fileId == other.fileId && chunkIndex == other.chunkIndex && ciphertext.contentEquals(other.ciphertext)
    }

    override fun hashCode(): Int {
        var result = fileId.hashCode()
        result = 31 * result + chunkIndex
        result = 31 * result + ciphertext.contentHashCode()
        return result
    }
}

data class AckPayload(
    val fileId: UUID,
    val chunkIndex: Int,
)

data class FileEndPayload(
    val fileId: UUID,
    val sha256: String,
)

data class SnapTransferProgress(
    val acknowledgedChunks: Int,
    val totalChunks: Int,
) {
    val fraction: Float
        get() = if (totalChunks > 0) acknowledgedChunks.toFloat() / totalChunks else 0f
}

/** Transport-agnostic SNAP frame encoder/decoder. */
interface SnapFrameCodec {
    fun encode(frame: SnapFrame): ByteArray
    fun decode(bytes: ByteArray): SnapFrame
}

/** Default cross-platform SNAP codec implementation. */
object SnapTransferProtocol : SnapFrameCodec {
    const val MAGIC = "SNAP"
    const val HEADER_SIZE = 13
    const val DEFAULT_CHUNK_SIZE = 32 * 1024
    const val UUID_BYTE_COUNT = 16
    const val SHA256_FIELD_LENGTH = 64

    const val TYPE_FILE_BEGIN: Byte = 0x01
    const val TYPE_FILE_CHUNK: Byte = 0x02
    const val TYPE_FILE_END: Byte = 0x03
    const val TYPE_ACK: Byte = 0x04
    const val TYPE_ABORT: Byte = 0x05

    private val gson = Gson()

    override fun encode(frame: SnapFrame): ByteArray =
        encodeFrame(frame.type, frame.sequence, frame.payload)

    override fun decode(bytes: ByteArray): SnapFrame = decodeFrame(bytes)

    fun encodeFileBegin(meta: FileBeginMeta): ByteArray =
        encodeFrame(SnapFrameType.FILE_BEGIN, 0, gson.toJson(meta).toByteArray(Charsets.UTF_8))

    fun encodeFileChunk(chunk: ChunkPayload): ByteArray {
        val payload = ByteBuffer.allocate(UUID_BYTE_COUNT + 4 + chunk.ciphertext.size)
            .order(ByteOrder.BIG_ENDIAN)
            .put(uuidToBytes(chunk.fileId))
            .putInt(chunk.chunkIndex)
            .put(chunk.ciphertext)
            .array()
        return encodeFrame(SnapFrameType.FILE_CHUNK, chunk.chunkIndex, payload)
    }

    fun encodeFileChunk(fileId: UUID, chunkIndex: Int, ciphertext: ByteArray): ByteArray =
        encodeFileChunk(ChunkPayload(fileId, chunkIndex, ciphertext))

    fun encodeFileEnd(end: FileEndPayload): ByteArray {
        val payload = ByteBuffer.allocate(UUID_BYTE_COUNT + SHA256_FIELD_LENGTH)
            .order(ByteOrder.BIG_ENDIAN)
            .put(uuidToBytes(end.fileId))
            .put(end.sha256.toByteArray(Charsets.UTF_8).copyOf(SHA256_FIELD_LENGTH))
            .array()
        return encodeFrame(SnapFrameType.FILE_END, 0, payload)
    }

    fun encodeFileEnd(fileId: UUID, sha256: String): ByteArray =
        encodeFileEnd(FileEndPayload(fileId, sha256))

    fun encodeAck(ack: AckPayload): ByteArray {
        val payload = ByteBuffer.allocate(UUID_BYTE_COUNT + 4)
            .order(ByteOrder.BIG_ENDIAN)
            .put(uuidToBytes(ack.fileId))
            .putInt(ack.chunkIndex)
            .array()
        return encodeFrame(SnapFrameType.ACK, ack.chunkIndex, payload)
    }

    fun encodeAck(fileId: UUID, chunkIndex: Int): ByteArray =
        encodeAck(AckPayload(fileId, chunkIndex))

    const val SESSION_COMPLETE_REASON = "session-complete"

    fun encodeSessionComplete(totalFiles: Int): ByteArray {
        val reason = "$SESSION_COMPLETE_REASON:$totalFiles"
        return encodeFrame(SnapFrameType.ABORT, 0, reason.toByteArray(Charsets.UTF_8))
    }

    fun parseSessionComplete(payload: ByteArray): Int? {
        val reason = payload.toString(Charsets.UTF_8)
        if (!reason.startsWith(SESSION_COMPLETE_REASON)) return null
        return reason.substringAfter(':', "").toIntOrNull()
    }

    fun decodeFrame(bytes: ByteArray): SnapFrame {
        if (bytes.size < HEADER_SIZE) throw SnapProtocolException.FrameTooShort()
        val magic = String(bytes, 0, 4, Charsets.US_ASCII)
        if (magic != MAGIC) throw SnapProtocolException.InvalidMagic()
        val type = SnapFrameType.fromCode(bytes[4])
        val seq = readUInt32(bytes, 5)
        val len = readUInt32(bytes, 9)
        val payloadEnd = HEADER_SIZE + len
        if (bytes.size < payloadEnd) throw SnapProtocolException.TruncatedPayload()
        val payload = bytes.copyOfRange(HEADER_SIZE, payloadEnd)
        return SnapFrame(type, seq, payload)
    }

    fun parseFileBegin(payload: ByteArray): FileBeginMeta =
        gson.fromJson(payload.toString(Charsets.UTF_8), FileBeginMeta::class.java)

    fun parseFileChunk(payload: ByteArray): ChunkPayload {
        if (payload.size < UUID_BYTE_COUNT + 4) {
            throw SnapProtocolException.InvalidPayload("FILE_CHUNK payload too short")
        }
        val fileId = bytesToUUID(payload.copyOfRange(0, UUID_BYTE_COUNT))
        val index = readUInt32(payload, UUID_BYTE_COUNT)
        val cipher = payload.copyOfRange(UUID_BYTE_COUNT + 4, payload.size)
        return ChunkPayload(fileId, index, cipher)
    }

    fun parseFileEnd(payload: ByteArray): FileEndPayload {
        if (payload.size < UUID_BYTE_COUNT + SHA256_FIELD_LENGTH) {
            throw SnapProtocolException.InvalidPayload("FILE_END payload too short")
        }
        val fileId = bytesToUUID(payload.copyOfRange(0, UUID_BYTE_COUNT))
        val hashBytes = payload.copyOfRange(UUID_BYTE_COUNT, UUID_BYTE_COUNT + SHA256_FIELD_LENGTH)
        val sha = hashBytes.takeWhile { it != 0.toByte() }.toByteArray().toString(Charsets.UTF_8)
        return FileEndPayload(fileId, sha)
    }

    fun parseAck(payload: ByteArray): AckPayload {
        if (payload.size < UUID_BYTE_COUNT + 4) {
            throw SnapProtocolException.InvalidPayload("ACK payload too short")
        }
        val fileId = bytesToUUID(payload.copyOfRange(0, UUID_BYTE_COUNT))
        val index = readUInt32(payload, UUID_BYTE_COUNT)
        return AckPayload(fileId, index)
    }

    private fun encodeFrame(type: SnapFrameType, seq: Int, payload: ByteArray): ByteArray {
        val buffer = ByteBuffer.allocate(HEADER_SIZE + payload.size).order(ByteOrder.BIG_ENDIAN)
        buffer.put(MAGIC.toByteArray(Charsets.US_ASCII))
        buffer.put(type.code)
        buffer.putInt(seq)
        buffer.putInt(payload.size)
        buffer.put(payload)
        return buffer.array()
    }

    private fun readUInt32(bytes: ByteArray, offset: Int): Int =
        ByteBuffer.wrap(bytes, offset, 4).order(ByteOrder.BIG_ENDIAN).int

    /** RFC 4122 byte order — matches iOS `uuid_t` layout. */
    fun uuidToBytes(id: UUID): ByteArray {
        val buffer = ByteBuffer.allocate(UUID_BYTE_COUNT).order(ByteOrder.BIG_ENDIAN)
        buffer.putLong(id.mostSignificantBits)
        buffer.putLong(id.leastSignificantBits)
        return buffer.array()
    }

    fun bytesToUUID(bytes: ByteArray): UUID {
        val buffer = ByteBuffer.wrap(bytes).order(ByteOrder.BIG_ENDIAN)
        return UUID(buffer.long, buffer.long)
    }
}

/**
 * Tracks receiver-side chunk assembly and ACK-based progress.
 *
 * ## State machine (per fileId)
 *  - AwaitingBegin → Started (after `FILE_BEGIN` arrives)
 *  - Started → Complete (after the last chunk and matching `FILE_END` are seen)
 *
 * Out-of-order chunks arriving before [onFileBegin] are dropped with a
 * warning — they cannot be safely assembled because the chunk count,
 * mime type and SHA-256 haven't been negotiated yet.
 */
class SnapChunkAssembler {

    private enum class Phase { AwaitingBegin, Started, Complete }

    private data class FileState(
        val meta: FileBeginMeta,
        val chunks: MutableMap<Int, ByteArray> = mutableMapOf(),
        val acked: MutableSet<Int> = mutableSetOf(),
        var phase: Phase = Phase.Started,
    )

    private val files = mutableMapOf<UUID, FileState>()

    fun onFileBegin(meta: FileBeginMeta) {
        val id = UUID.fromString(meta.fileId)
        files[id] = FileState(meta = meta)
    }

    fun onChunk(fileId: UUID, chunkIndex: Int, ciphertext: ByteArray) {
        val state = files[fileId]
        if (state == null) {
            // Reject orphan chunk — the FSM treats this as a corrupt-frame event.
            Timber.w("orphan FILE_CHUNK for $fileId index=$chunkIndex (no FILE_BEGIN)")
            return
        }
        if (state.phase == Phase.Complete) {
            Timber.w("FILE_CHUNK for completed file $fileId index=$chunkIndex")
            return
        }
        if (chunkIndex < 0 || chunkIndex >= state.meta.chunkCount) {
            Timber.w("FILE_CHUNK out of bounds: $chunkIndex >= ${state.meta.chunkCount}")
            return
        }
        state.chunks[chunkIndex] = ciphertext
    }

    fun onAck(fileId: UUID, chunkIndex: Int) {
        val state = files[fileId] ?: return
        if (state.phase == Phase.Complete) return
        state.acked.add(chunkIndex)
    }

    fun onFileEnd(fileId: UUID) {
        val state = files[fileId] ?: return
        if (state.phase == Phase.Complete) return
        if (state.chunks.size == state.meta.chunkCount) {
            state.phase = Phase.Complete
        } else {
            Timber.w(
                "FILE_END before all chunks: ${state.chunks.size}/${state.meta.chunkCount} for $fileId",
            )
        }
    }

    fun progress(fileId: UUID): SnapTransferProgress? {
        val state = files[fileId] ?: return null
        return SnapTransferProgress(state.acked.size, state.meta.chunkCount)
    }

    fun isComplete(fileId: UUID): Boolean = files[fileId]?.phase == Phase.Complete

    fun orderedCiphertext(fileId: UUID): List<ByteArray>? {
        val state = files[fileId] ?: return null
        if (state.phase != Phase.Complete) return null
        return (0 until state.meta.chunkCount).map { state.chunks.getValue(it) }
    }

    fun meta(fileId: UUID): FileBeginMeta? = files[fileId]?.meta

    fun receivedChunkCount(fileId: UUID): Int = files[fileId]?.chunks?.size ?: 0

    fun clear(fileId: UUID) {
        files.remove(fileId)
    }
}
