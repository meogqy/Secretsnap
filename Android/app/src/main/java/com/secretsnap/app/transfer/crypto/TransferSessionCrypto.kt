/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.crypto

import android.util.Base64
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.MessageDigest
import java.security.spec.ECGenParameterSpec
import java.security.spec.X509EncodedKeySpec
import javax.crypto.Cipher
import javax.crypto.KeyAgreement
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Ephemeral ECDH (P-256) session keys shared via QR signaling bundles.
 * Replaces the previous per-device Android Keystore approach.
 */
@Singleton
class TransferSessionCrypto @Inject constructor() {

    private var keyPair = generateKeyPair()

    fun resetEphemeralKeys() {
        keyPair = generateKeyPair()
    }

    fun ephemeralPublicKeyBase64(): String =
        Base64.encodeToString(keyPair.public.encoded, Base64.NO_WRAP)

    fun deriveSessionKey(peerPublicKeyBase64: String): ByteArray {
        val peerBytes = Base64.decode(peerPublicKeyBase64, Base64.NO_WRAP)
        val peerKey = KeyFactory.getInstance("EC").generatePublic(X509EncodedKeySpec(peerBytes))
        val agreement = KeyAgreement.getInstance("ECDH")
        agreement.init(keyPair.private)
        agreement.doPhase(peerKey, true)
        return hkdfSha256(agreement.generateSecret(), "secretsnap-transfer-v1", 32)
    }

    fun encrypt(plaintext: ByteArray, sessionKey: ByteArray): ByteArray {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, SecretKeySpec(sessionKey, "AES"))
        val iv = cipher.iv
        val ciphertext = cipher.doFinal(plaintext)
        return iv + ciphertext
    }

    fun decrypt(payload: ByteArray, sessionKey: ByteArray): ByteArray {
        require(payload.size > IV_LENGTH) { "Invalid encrypted payload" }
        val iv = payload.copyOfRange(0, IV_LENGTH)
        val ciphertext = payload.copyOfRange(IV_LENGTH, payload.size)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, SecretKeySpec(sessionKey, "AES"), GCMParameterSpec(GCM_TAG_LENGTH, iv))
        return cipher.doFinal(ciphertext)
    }

    fun sha256Hex(data: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(data)
        return digest.joinToString("") { "%02x".format(it) }
    }

    private fun hkdfSha256(ikm: ByteArray, info: String, length: Int): ByteArray {
        val prk = MessageDigest.getInstance("SHA-256").digest(ikm)
        val infoBytes = info.toByteArray(Charsets.UTF_8)
        val input = prk + infoBytes + byteArrayOf(1)
        return MessageDigest.getInstance("SHA-256").digest(input).copyOf(length)
    }

    companion object {
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val GCM_TAG_LENGTH = 128
        private const val IV_LENGTH = 12

        private fun generateKeyPair() = KeyPairGenerator.getInstance("EC").apply {
            initialize(ECGenParameterSpec("secp256r1"))
        }.generateKeyPair()
    }
}
