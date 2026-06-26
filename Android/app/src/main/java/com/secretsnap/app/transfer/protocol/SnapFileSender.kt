/*
 *   Copyright 2020–2026 Leon Latsch
 *
 *   Licensed under the Apache License, Version 2.0 (the "License");
 *   you may not use this file except in compliance with the License.
 *   You may obtain a copy of the License at
 *
 *        http://www.apache.org/licenses/LICENSE-2.0
 *
 *   Unless required by applicable law or agreed to in writing, software
 *   distributed under the License is distributed on an "AS IS" BASIS,
 *   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *   See the License for the specific language governing permissions and
 *   limitations under the License.
 */

package com.secretsnap.app.transfer.protocol

import com.secretsnap.app.transfer.crypto.TransferSessionCrypto
import kotlinx.coroutines.delay
import kotlinx.coroutines.withTimeout
import timber.log.Timber
import java.io.IOException
import java.util.UUID

/**
 * Reliable sender for a single file's chunks.
 *
 * ## Robustness contract
 *  - On any transient failure (ACK timeout, IOException on send), the
 *    sender retries with an *exponentially-shrinking chunk size* down to
 *    [MIN_CHUNK_SIZE]. This handles OEM WiFi buffers that drop 32 KiB
 *    frames but accept 4 KiB.
 *  - After [MAX_CHUNK_RETRIES] failures on the same chunk the sender
 *    surfaces a typed exception — the FSM layer is responsible for
 *    triggering "reconnect + rediscovery" rather than killing the app.
 *  - The sender never silently drops bytes: either every byte reaches the
 *    peer or an exception is thrown.
 */
object SnapFileSender {
    const val ACK_TIMEOUT_MS = 30_000L
    internal const val MAX_CHUNK_RETRIES = 3
    internal const val MIN_CHUNK_SIZE = 4 * 1024

    class TransientChunkFailure(val chunkIndex: Int, cause: Throwable) :
        IOException("Transient failure on chunk $chunkIndex", cause)

    class PermanentChunkFailure(val chunkIndex: Int, cause: Throwable) :
        IOException("Permanent failure on chunk $chunkIndex", cause)

    suspend fun sendFile(
        send: (ByteArray) -> Unit,
        bytes: ByteArray,
        fileName: String,
        mimeType: String,
        sessionKey: ByteArray,
        crypto: TransferSessionCrypto,
        fileId: UUID = UUID.randomUUID(),
        waitForAck: (suspend (UUID, Int) -> Unit)? = null,
        onProgress: (Long, Long) -> Unit,
    ) {
        // Begin with the negotiated chunk size; reduce on retry.
        var chunkSize = SnapTransferProtocol.DEFAULT_CHUNK_SIZE
        val chunkCount = maxOf(1, (bytes.size + chunkSize - 1) / chunkSize)
        val sha = crypto.sha256Hex(bytes)
        val begin = FileBeginMeta(
            fileId = fileId.toString(),
            fileName = fileName,
            mimeType = mimeType,
            totalSize = bytes.size.toLong(),
            chunkCount = chunkCount,
            sha256 = sha,
        )
        send(SnapTransferProtocol.encodeFileBegin(begin))

        var offset = 0
        var index = 0
        while (offset < bytes.size) {
            val end = minOf(offset + chunkSize, bytes.size)
            val chunk = bytes.copyOfRange(offset, end)
            val cipher = crypto.encrypt(chunk, sessionKey)
            val frame = SnapTransferProtocol.encodeFileChunk(fileId, index, cipher)

            try {
                sendWithAckRetry(
                    send = send,
                    frame = frame,
                    fileId = fileId,
                    index = index,
                    waitForAck = waitForAck,
                )
            } catch (transient: TransientChunkFailure) {
                // Retry with smaller chunk size — most often this recovers
                // a flaky OEM socket / WebRTC DataChannel flow control.
                if (chunkSize <= MIN_CHUNK_SIZE) {
                    throw PermanentChunkFailure(index, transient)
                }
                val reduced = maxOf(MIN_CHUNK_SIZE, chunkSize / 2)
                Timber.w(
                    transient,
                    "chunk $index failed at size=$chunkSize, retrying at $reduced",
                )
                chunkSize = reduced
                // Do not advance offset — re-send the same chunk at smaller size.
                continue
            } catch (perm: PermanentChunkFailure) {
                throw perm
            }

            offset = end
            index += 1
            onProgress(offset.toLong(), bytes.size.toLong())
        }
        send(SnapTransferProtocol.encodeFileEnd(fileId, sha))
    }

    private suspend fun sendWithAckRetry(
        send: (ByteArray) -> Unit,
        frame: ByteArray,
        fileId: UUID,
        index: Int,
        waitForAck: (suspend (UUID, Int) -> Unit)?,
    ) {
        var attempt = 0
        while (true) {
            try {
                send(frame)
                if (waitForAck != null) {
                    withTimeout(ACK_TIMEOUT_MS) { waitForAck(fileId, index) }
                } else {
                    delay(2)
                }
                return
            } catch (io: IOException) {
                attempt += 1
                if (attempt >= MAX_CHUNK_RETRIES) {
                    throw TransientChunkFailure(index, io)
                }
                Timber.w(io, "send retry $attempt for chunk $index")
                delay(50L * attempt)
            } catch (timeout: kotlinx.coroutines.TimeoutCancellationException) {
                attempt += 1
                if (attempt >= MAX_CHUNK_RETRIES) {
                    throw TransientChunkFailure(index, timeout)
                }
                Timber.w(timeout, "ack timeout retry $attempt for chunk $index")
                delay(50L * attempt)
            }
        }
    }
}