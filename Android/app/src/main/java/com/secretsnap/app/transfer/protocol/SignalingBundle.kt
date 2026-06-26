/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.protocol

import android.util.Base64
import com.google.gson.Gson
import com.google.gson.annotations.SerializedName
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.nio.charset.StandardCharsets
import java.util.UUID
import java.util.zip.Deflater
import java.util.zip.Inflater

/** WebRTC SDP + ICE payload exchanged via QR (no cloud signaling). */
data class SignalingBundle(
    @SerializedName("v") val version: Int = PROTOCOL_VERSION,
    @SerializedName("role") val role: String,
    @SerializedName("sdp") val sdp: String,
    @SerializedName("ice") val iceCandidates: List<IceCandidateDto> = emptyList(),
    @SerializedName("ephemeralPub") val ephemeralPublicKeyBase64: String,
    @SerializedName("sessionId") val sessionId: String = UUID.randomUUID().toString(),
    @SerializedName("expiresAt") val expiresAtEpochSeconds: Long = defaultExpiresAt(),
) {
    val isOffer: Boolean get() = role == ROLE_OFFER
    val isAnswer: Boolean get() = role == ROLE_ANSWER

    fun encodeForQR(): String {
        val json = gson.toJson(this).toByteArray(StandardCharsets.UTF_8)
        val compressed = gzip(json)
        val payload = Base64.encodeToString(compressed, Base64.URL_SAFE or Base64.NO_WRAP)
        return "$QR_SCHEME$COMPRESSION_PREFIX$payload"
    }

    companion object {
        const val PROTOCOL_VERSION = 1
        const val ROLE_OFFER = "offer"
        const val ROLE_ANSWER = "answer"
        private const val QR_SCHEME = "secretsnap://transfer/v1#"
        private const val COMPRESSION_PREFIX = "z1."
        private val gson = Gson()

        fun decodeFromQR(raw: String): SignalingBundle {
            val trimmed = raw.trim()
            val payload = when {
                trimmed.startsWith(QR_SCHEME) -> trimmed.removePrefix(QR_SCHEME)
                trimmed.startsWith("secretsnap://transfer") -> trimmed.substringAfter('#', trimmed)
                else -> trimmed
            }
            val jsonBytes = if (payload.startsWith(COMPRESSION_PREFIX)) {
                val encoded = payload.removePrefix(COMPRESSION_PREFIX)
                gunzip(Base64.decode(encoded, Base64.URL_SAFE))
            } else {
                Base64.decode(payload, Base64.URL_SAFE)
            }
            val json = String(jsonBytes, StandardCharsets.UTF_8)
            return gson.fromJson(json, SignalingBundle::class.java)
        }

        fun trimIceForQR(candidates: List<IceCandidateDto>): List<IceCandidateDto> {
            return candidates
                .sortedBy { score(it.candidate) }
                .take(6)
        }

        private fun score(candidate: String): Int = when {
            candidate.contains("typ host") -> 0
            candidate.contains("typ srflx") -> 1
            candidate.contains("typ prflx") -> 2
            else -> 3
        }

        private fun gzip(input: ByteArray): ByteArray {
            val deflater = Deflater()
            deflater.setInput(input)
            deflater.finish()
            val buffer = ByteArray(maxOf(256, input.size * 2))
            val count = deflater.deflate(buffer)
            deflater.end()
            return buffer.copyOf(count)
        }

        private fun gunzip(input: ByteArray): ByteArray {
            val inflater = Inflater()
            inflater.setInput(input)
            val buffer = ByteArray(maxOf(4096, input.size * 4))
            val count = inflater.inflate(buffer)
            inflater.end()
            return buffer.copyOf(count)
        }

        fun isExpired(bundle: SignalingBundle, nowEpochSeconds: Long = System.currentTimeMillis() / 1000): Boolean =
            bundle.expiresAtEpochSeconds < nowEpochSeconds

        private fun defaultExpiresAt(): Long = System.currentTimeMillis() / 1000 + 300
    }
}

data class IceCandidateDto(
    @SerializedName("sdpMid") val sdpMid: String?,
    @SerializedName("sdpMLineIndex") val sdpMLineIndex: Int,
    @SerializedName("candidate") val candidate: String,
)
