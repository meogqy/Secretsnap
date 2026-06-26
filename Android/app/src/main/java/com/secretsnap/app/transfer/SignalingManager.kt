/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import com.secretsnap.app.transfer.protocol.IceCandidateDto
import com.secretsnap.app.transfer.protocol.SignalingBundle

/** QR signaling encode/decode and ICE candidate shaping (transport-agnostic). */
object SignalingManager {
    const val MAX_ICE_CANDIDATES = 6
    const val CONNECTION_TIMEOUT_MS = 6_000L

    fun encodeForQR(bundle: SignalingBundle): String {
        val shaped = bundle.copy(iceCandidates = trimIceForQR(bundle.iceCandidates))
        return shaped.encodeForQR()
    }

    fun decodeFromQR(raw: String): SignalingBundle {
        val bundle = SignalingBundle.decodeFromQR(raw)
        if (SignalingBundle.isExpired(bundle)) {
            error("QR code expired")
        }
        return bundle
    }

    fun trimIceForQR(candidates: List<IceCandidateDto>): List<IceCandidateDto> =
        candidates
            .filter { isLanCandidate(it.candidate) }
            .sortedBy { score(it.candidate) }
            .take(MAX_ICE_CANDIDATES)

    fun isLanCandidate(candidate: String): Boolean =
        candidate.contains("typ host") || candidate.contains("typ srflx")

    private fun score(candidate: String): Int = when {
        candidate.contains("typ host") -> 0
        candidate.contains("typ srflx") -> 1
        else -> 3
    }
}
