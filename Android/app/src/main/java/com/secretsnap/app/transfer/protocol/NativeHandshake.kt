/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.protocol

import com.google.gson.Gson
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferPlatform
import java.nio.charset.StandardCharsets

data class NativeHandshake(
    val magic: String = "SNAP-HELLO",
    val proto: Int = 1,
    val platform: String = "android",
    val ephemeralPub: String,
    val supportedModes: List<String> = listOf("native", "webrtc"),
) {
    fun encoded(): ByteArray = gson.toJson(this).toByteArray(StandardCharsets.UTF_8)

    companion object {
        private val gson = Gson()

        fun decodeIfHandshake(data: ByteArray): NativeHandshake? {
            if (data.isEmpty() || data[0] != '{'.code.toByte()) return null
            return runCatching {
                gson.fromJson(String(data, StandardCharsets.UTF_8), NativeHandshake::class.java)
            }.getOrNull()
        }
    }
}
