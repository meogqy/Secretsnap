/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.protocol

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class SignalingBundleTest {
    @Test
    fun compressedQrRoundTrip() {
        val bundle = SignalingBundle(
            role = SignalingBundle.ROLE_OFFER,
            sdp = "v=0\r\no=- 0 0 IN IP4 127.0.0.1\r\n",
            iceCandidates = listOf(
                IceCandidateDto(sdpMid = "0", sdpMLineIndex = 0, candidate = "candidate:1 typ host"),
            ),
            ephemeralPublicKeyBase64 = "dGVzdA==",
            sessionId = "session-123",
            expiresAtEpochSeconds = (System.currentTimeMillis() / 1000) + 300,
        )

        val qr = bundle.encodeForQR()
        assertTrue(qr.contains("secretsnap://transfer/v1#"))
        assertTrue(qr.contains("z1."))

        val decoded = SignalingBundle.decodeFromQR(qr)
        assertEquals(bundle.sessionId, decoded.sessionId)
        assertEquals(bundle.role, decoded.role)
        assertEquals(bundle.ephemeralPublicKeyBase64, decoded.ephemeralPublicKeyBase64)
        assertEquals(1, decoded.iceCandidates.size)
    }
}
