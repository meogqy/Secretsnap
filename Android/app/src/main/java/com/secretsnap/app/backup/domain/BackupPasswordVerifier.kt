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

package com.secretsnap.app.backup.domain

import android.net.Uri
import com.secretsnap.app.backup.data.BackupMetaData
import com.secretsnap.app.backup.data.PhotoBackup
import com.secretsnap.app.encryption.domain.crypto.CryptoEngine
import com.secretsnap.app.encryption.domain.handlers.WrongVaultPasswordException
import com.secretsnap.app.encryption.domain.models.Session
import com.secretsnap.app.io.IO
import com.secretsnap.app.model.database.entity.PHOTOK_FILE_EXTENSION
import com.secretsnap.app.model.database.entity.PhotoType
import javax.inject.Inject

/**
 * Secondary verification for V5 backups that lack [vmkDigest] in metadata.
 * Probe-decrypts one payload and checks known file signatures.
 */
class BackupPasswordVerifier @Inject constructor(
    private val io: IO,
    private val cryptoEngine: CryptoEngine,
) {

    fun verifyPayloadIfNeeded(
        uri: Uri,
        metaData: BackupMetaData.V5,
        session: Session,
    ) {
        if (metaData.params.vmkDigest != null) return
        val photo = metaData.photos.firstOrNull() ?: return

        val zipInputStream = io.zip.openZipInput(uri)
        try {
            var ze = zipInputStream.nextEntry
            val targetName = "${photo.uuid}$PHOTOK_FILE_EXTENSION"
            while (ze != null) {
                if (ze.name == targetName) {
                    val decryptStream = cryptoEngine.createDecryptStream(zipInputStream, session)
                        ?: throw WrongVaultPasswordException()
                    val header = ByteArray(16)
                    val read = decryptStream.read(header)
                    decryptStream.close()
                    if (!looksLikeValidPayload(header, read, photo.type)) {
                        throw WrongVaultPasswordException()
                    }
                    return
                }
                ze = zipInputStream.nextEntry
            }
            throw WrongVaultPasswordException()
        } finally {
            zipInputStream.close()
        }
    }

    private fun looksLikeValidPayload(header: ByteArray, read: Int, type: PhotoType): Boolean {
        if (read < 4) return false
        return when (type) {
            PhotoType.JPEG -> header[0] == 0xFF.toByte() && header[1] == 0xD8.toByte() && header[2] == 0xFF.toByte()
            PhotoType.PNG -> header[0] == 0x89.toByte() && header[1] == 0x50.toByte()
                    && header[2] == 0x4E.toByte() && header[3] == 0x47.toByte()
            PhotoType.GIF -> read >= 3 && header[0] == 'G'.code.toByte()
                    && header[1] == 'I'.code.toByte() && header[2] == 'F'.code.toByte()
            PhotoType.WEBP -> read >= 12 && header.copyOfRange(0, 4).contentEquals("RIFF".toByteArray())
                    && header.copyOfRange(8, 12).contentEquals("WEBP".toByteArray())
            PhotoType.HEIC -> read >= 12 && header.copyOfRange(4, 8).contentEquals("ftyp".toByteArray())
            PhotoType.MP4, PhotoType.MOV, PhotoType.MPEG, PhotoType.WEBM ->
                read >= 8 && header.copyOfRange(4, 8).contentEquals("ftyp".toByteArray())
            PhotoType.MKV -> header[0] == 0x1A.toByte() && header[1] == 0x45.toByte()
                    && header[2] == 0xDF.toByte() && header[3] == 0xA3.toByte()
            else -> read >= 16
        }
    }
}
