/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.capture

import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.database.entity.PhotoType
import com.secretsnap.app.model.repositories.PhotoRepository
import com.secretsnap.app.settings.data.Config
import kotlinx.coroutines.delay
import timber.log.Timber
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class VaultCaptureService @Inject constructor(
    private val photoRepository: PhotoRepository,
    private val sessionRepository: SessionRepository,
) {
    suspend fun ingestCapture(
        file: File,
        kind: VaultCaptureKind,
        validityDays: Int,
    ): Boolean {
        if (runCatching { sessionRepository.require() }.isFailure) {
            Timber.e("Capture ingest aborted: vault is locked")
            return false
        }

        if (!waitForStableFile(file)) {
            Timber.e("Capture file not ready: ${file.absolutePath}")
            return false
        }

        val workingFile = copyForIngest(file) ?: return false

        return try {
            val importedAt = System.currentTimeMillis()
            val expiresAt = Config.expiresAt(importedAt, Config.clampCaptureValidityDays(validityDays))
            val token = timestampToken()
            val fileName = when (kind) {
                VaultCaptureKind.PHOTO -> "IMG_$token.jpg"
                VaultCaptureKind.VIDEO -> "VID_$token.mp4"
                VaultCaptureKind.AUDIO -> "Recording $token.m4a"
            }
            val type = when (kind) {
                VaultCaptureKind.PHOTO -> PhotoType.JPEG
                VaultCaptureKind.VIDEO -> PhotoType.MP4
                VaultCaptureKind.AUDIO -> PhotoType.M4A
            }

            val photo = Photo(
                fileName = fileName,
                importedAt = importedAt,
                type = type,
                lastModified = importedAt,
                expiresAt = expiresAt,
            )

            workingFile.inputStream().use { input ->
                photoRepository.createPhotoFromStream(
                    photo = photo,
                    source = input,
                    thumbnailSource = workingFile,
                )
            }
        } catch (e: Throwable) {
            Timber.e(e, "Failed to ingest capture (${kind.name})")
            false
        } finally {
            file.delete()
            workingFile.delete()
        }
    }

    /**
     * MIUI camera apps may return before the file is fully flushed to disk.
     */
    private suspend fun waitForStableFile(file: File): Boolean {
        var lastSize = -1L
        repeat(WAIT_ATTEMPTS) {
            if (!file.exists()) {
                delay(WAIT_STEP_MS)
                return@repeat
            }
            val size = file.length()
            if (size > 0L && size == lastSize) return true
            lastSize = size
            delay(WAIT_STEP_MS)
        }
        return file.exists() && file.length() > 0L
    }

    private fun copyForIngest(source: File): File? = runCatching {
        val dest = File(source.parentFile, "ingest_${source.name}")
        source.copyTo(dest, overwrite = true)
        dest
    }.onFailure { error ->
        Timber.e(error, "Failed to copy capture file for ingest")
    }.getOrNull()

    private fun timestampToken(): String =
        SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date())

    companion object {
        private const val WAIT_ATTEMPTS = 15
        private const val WAIT_STEP_MS = 200L
    }
}
