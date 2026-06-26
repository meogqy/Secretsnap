/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.security

import com.secretsnap.app.model.repositories.PhotoRepository
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Deletes vault items whose [com.secretsnap.app.model.database.entity.Photo.expiresAt] has passed.
 */
@Singleton
class ContentExpirationService @Inject constructor(
    private val photoRepository: PhotoRepository,
) {
    suspend fun purgeExpired(): Int {
        val now = System.currentTimeMillis()
        val expired = photoRepository.findAllPhotosByImportDateDesc()
            .filter { photo ->
                val expiresAt = photo.expiresAt
                expiresAt != null && expiresAt <= now
            }
        expired.forEach { photoRepository.safeDeletePhoto(it) }
        return expired.size
    }
}
