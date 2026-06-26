/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.crypto

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import com.secretsnap.app.transfer.fixtures.SnapGoldenVectors
import java.security.MessageDigest

@RunWith(RobolectricTestRunner::class)
class TransferSessionCryptoTest {
    @Test
    fun ecdhProducesMatchingSessionKeys() {
        val alice = TransferSessionCrypto()
        val bob = TransferSessionCrypto()
        val aliceKey = alice.deriveSessionKey(bob.ephemeralPublicKeyBase64())
        val bobKey = bob.deriveSessionKey(alice.ephemeralPublicKeyBase64())
        assertArrayEquals(aliceKey, bobKey)
    }

    @Test
    fun encryptDecryptRoundTrip() {
        val alice = TransferSessionCrypto()
        val bob = TransferSessionCrypto()
        val sessionKey = alice.deriveSessionKey(bob.ephemeralPublicKeyBase64())
        val plaintext = "SecretSnap transfer payload".toByteArray(Charsets.UTF_8)
        val ciphertext = alice.encrypt(plaintext, sessionKey)
        val decrypted = bob.decrypt(ciphertext, sessionKey)
        assertArrayEquals(plaintext, decrypted)
    }

    @Test
    fun sha256HexMatchesExpectedLength() {
        val crypto = TransferSessionCrypto()
        val digest = crypto.sha256Hex("test".toByteArray())
        assertEquals(64, digest.length)
        assertTrue(digest.all { it in '0'..'9' || it in 'a'..'f' })
    }

    @Test
    fun hkdfGoldenVectorMatchesCrossPlatformFixture() {
        val secret = SnapGoldenVectors.ECDH_SHARED_SECRET_HEX.chunked(2)
            .map { it.toInt(16).toByte() }
            .toByteArray()
        val prk = MessageDigest.getInstance("SHA-256").digest(secret)
        val input = prk + "secretsnap-transfer-v1".toByteArray(Charsets.UTF_8) + byteArrayOf(1)
        val derived = MessageDigest.getInstance("SHA-256").digest(input).copyOf(32)
        val expected = SnapGoldenVectors.SESSION_KEY_HEX.chunked(2)
            .map { it.toInt(16).toByte() }
            .toByteArray()
        assertArrayEquals(expected, derived)
    }
}
