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

import com.google.gson.Gson
import com.google.gson.annotations.SerializedName
import java.nio.charset.StandardCharsets

/**
 * Cross-platform SNAP transfer envelope.
 *
 * Every wire frame that is NOT a raw business chunk (FILE_BEGIN/CHUNK/END/ACK)
 * is serialized as one of these envelopes. Envelopes are JSON to keep iOS and
 * desktop clients trivial to parse — no protobuf runtime needed.
 *
 * Lifecycle:
 *   1. Sender emits [Hello]  →  Receiver validates, replies [HelloAck] or [Error].
 *   2. Both sides schedule application-layer [Ping] / [Pong] every PING_INTERVAL_MS.
 *   3. Only after the receiver's [HelloAck] does the sender start FILE_BEGIN frames.
 *
 * The protocol intentionally does NOT rely on TCP/WebRTC keep-alive because:
 *  - iOS may suspend the WebRTC DataChannel after ~30 s in background.
 *  - MIUI / EMUI / ColorOS kill the process when the app is backgrounded for
 *    longer than a few minutes — the underlying socket stays half-open for
 *    minutes before the OS emits a TCP RST. An application-level heartbeat
 *    shortens that detection window.
 */
object ProtocolEnvelope {
    private val gson = Gson()

    const val PROTOCOL_VERSION: Int = 2
    const val MAGIC: String = "SNAP-EV"
    const val PING_INTERVAL_MS: Long = 5_000L
    const val PING_TIMEOUT_MS: Long = 15_000L

    enum class DeviceType { ANDROID, IOS, DESKTOP }

    /**
     * Bit field — single field to keep QR / WebRTC payload small.
     * The integer is interpreted as unsigned by the receiver; on the wire
     * it serializes via Gson's default Long handling so cross-language
     * parsers don't need BigInteger.
     */
    @JvmInline
    value class Capabilities(val bits: Long) {
        companion object {
            val NONE = Capabilities(0L)
            val COMPRESSES_PAYLOAD = Capabilities(1L shl 0)
            val SUPPORTS_VIDEO_PREVIEW = Capabilities(1L shl 1)
            val SUPPORTS_LARGE_CHUNKS = Capabilities(1L shl 2)        // > 32 KiB
            val SUPPORTS_RESUME = Capabilities(1L shl 3)
            val SUPPORTS_MULTI_FILE = Capabilities(1L shl 4)
            val REQUIRES_BACKGROUND_FGS = Capabilities(1L shl 5)      // Android-only
            val BACKGROUND_RESTRICTED = Capabilities(1L shl 6)         // iOS / OEM

            fun all(vararg flags: Long): Capabilities =
                flags.fold(NONE) { acc, c -> Capabilities(acc.bits or c) }
        }

        fun has(flag: Capabilities): Boolean = bits and flag.bits != 0L

        override fun toString(): String = "Capabilities(0x${bits.toString(16)})"
    }

    /**
     * Common header for every envelope message. The wire format is:
     *   { "magic": "SNAP-EV", "kind": "<kind>", "sessionId": "<uuid>", "sentAt": <ms> }
     * Kind-specific fields live in the payload classes below.
     */
    @Suppress("unused")
    private data class Header(
        val magic: String = MAGIC,
        val kind: String,
        val sessionId: String,
        val sentAt: Long,
    )

    /**
     * Sent by the device initiating the transfer (typically the sender, but
     * the receiver may also initiate when answering an offer). Must be the
     * very first envelope exchanged after the transport becomes writable.
     */
    data class Hello(
        @SerializedName("k") val kind: String = KIND_HELLO,
        @SerializedName("sid") val sessionId: String,
        @SerializedName("v") val protocolVersion: Int = PROTOCOL_VERSION,
        @SerializedName("dev") val deviceType: DeviceType,
        @SerializedName("caps") val capabilities: Long,
        @SerializedName("maxChunk") val maxChunkSize: Int,
        @SerializedName("nonce") val nonce: String,
    )

    /**
     * Reply to [Hello]. The receiver confirms its protocol version and reports
     * any negotiated-down capabilities. If [error] is non-null the transfer
     * MUST be aborted.
     */
    data class HelloAck(
        @SerializedName("k") val kind: String = KIND_HELLO_ACK,
        @SerializedName("sid") val sessionId: String,
        @SerializedName("v") val protocolVersion: Int = PROTOCOL_VERSION,
        @SerializedName("dev") val deviceType: DeviceType,
        @SerializedName("caps") val capabilities: Long,
        @SerializedName("maxChunk") val maxChunkSize: Int,
        @SerializedName("nonce") val nonce: String,
        @SerializedName("err") val error: String? = null,
    )

    data class Ping(
        @SerializedName("k") val kind: String = KIND_PING,
        @SerializedName("sid") val sessionId: String,
        @SerializedName("ts") val timestampMs: Long,
    )

    data class Pong(
        @SerializedName("k") val kind: String = KIND_PONG,
        @SerializedName("sid") val sessionId: String,
        @SerializedName("ts") val timestampMs: Long,
        @SerializedName("echo") val echoedTimestampMs: Long,
    )

    data class Goodbye(
        @SerializedName("k") val kind: String = KIND_GOODBYE,
        @SerializedName("sid") val sessionId: String,
        @SerializedName("reason") val reason: String,
    )

    const val KIND_HELLO = "hello"
    const val KIND_HELLO_ACK = "hello-ack"
    const val KIND_PING = "ping"
    const val KIND_PONG = "pong"
    const val KIND_GOODBYE = "goodbye"

    /**
     * Encode any envelope as UTF-8 JSON bytes. All envelope classes are data
     * classes with @SerializedName keys so the wire format is compact.
     */
    fun encode(envelope: Any): ByteArray =
        gson.toJson(envelope).toByteArray(StandardCharsets.UTF_8)

    /**
     * Probe a byte stream for an envelope. Returns the parsed envelope and the
     * detected kind, or null if the buffer doesn't start with the envelope
     * magic (i.e. it's a regular SNAP business frame).
     */
    fun decode(bytes: ByteArray): EnvelopeResult? {
        if (bytes.isEmpty() || bytes[0] != '{'.code.toByte()) return null
        val text = runCatching { String(bytes, StandardCharsets.UTF_8) }.getOrNull() ?: return null
        val header = runCatching { gson.fromJson(text, EnvelopeHeader::class.java) }.getOrNull()
            ?: return null
        if (header.magic != MAGIC) return null
        val kind = header.kind ?: return null
        return when (kind) {
            KIND_HELLO -> EnvelopeResult(kind, runCatching { gson.fromJson(text, Hello::class.java) }.getOrNull())
            KIND_HELLO_ACK -> EnvelopeResult(kind, runCatching { gson.fromJson(text, HelloAck::class.java) }.getOrNull())
            KIND_PING -> EnvelopeResult(kind, runCatching { gson.fromJson(text, Ping::class.java) }.getOrNull())
            KIND_PONG -> EnvelopeResult(kind, runCatching { gson.fromJson(text, Pong::class.java) }.getOrNull())
            KIND_GOODBYE -> EnvelopeResult(kind, runCatching { gson.fromJson(text, Goodbye::class.java) }.getOrNull())
            else -> EnvelopeResult(kind, null)
        }
    }

    /**
     * Validate a received [Hello] against the local device's expectations.
     * Returns a [HelloAck] suitable for sending back, or a [HelloAck.error]
     * string describing why the handshake was rejected.
     */
    fun negotiate(local: Hello, remote: Hello): HelloAck {
        if (remote.protocolVersion != PROTOCOL_VERSION) {
            return HelloAck(
                sessionId = local.sessionId,
                protocolVersion = PROTOCOL_VERSION,
                deviceType = local.deviceType,
                capabilities = local.capabilities,
                maxChunkSize = local.maxChunkSize,
                nonce = local.nonce,
                error = "incompatible-protocol-version:${remote.protocolVersion}",
            )
        }
        val negotiatedChunk = minOf(local.maxChunkSize, remote.maxChunkSize).coerceAtLeast(1024)
        // Capability intersection — drop any flag neither side supports.
        val negotiatedCaps = local.capabilities and remote.capabilities
        return HelloAck(
            sessionId = local.sessionId,
            protocolVersion = PROTOCOL_VERSION,
            deviceType = local.deviceType,
            capabilities = negotiatedCaps,
            maxChunkSize = negotiatedChunk,
            nonce = local.nonce,
        )
    }

    data class EnvelopeResult(
        val kind: String,
        val payload: Any?,
    )

    /** Lightweight header used solely for routing in [decode]. */
    private data class EnvelopeHeader(
        @SerializedName("magic") val magic: String? = null,
        @SerializedName("k") val kind: String? = null,
    )
}