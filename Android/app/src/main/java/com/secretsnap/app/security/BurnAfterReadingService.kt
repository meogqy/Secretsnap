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

package com.secretsnap.app.security

import com.secretsnap.app.model.database.entity.DestructionPolicy
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.repositories.PhotoRepository
import javax.inject.Inject
import javax.inject.Singleton

data class BurnPolicy(
    val policy: DestructionPolicy = DestructionPolicy.NONE,
    val expiresAt: Long? = null,
    val maxViews: Int? = null,
)

@Singleton
class BurnAfterReadingService @Inject constructor(
    private val photoRepository: PhotoRepository,
) {

    suspend fun applyPolicy(photo: Photo, policy: BurnPolicy): Photo {
        val updated = photo.copy(
            destructionPolicy = policy.policy.value,
            expiresAt = policy.expiresAt,
            maxViews = policy.maxViews,
            viewCount = 0,
        )
        photoRepository.update(updated)
        return updated
    }

    suspend fun clearPolicy(photo: Photo): Photo {
        val updated = photo.copy(
            destructionPolicy = DestructionPolicy.NONE.value,
            expiresAt = null,
            maxViews = null,
            viewCount = 0,
        )
        photoRepository.update(updated)
        return updated
    }

    /**
     * Records a view and destroys the photo when burn conditions are met.
     *
     * @return true if the photo was destroyed.
     */
    suspend fun recordViewAndMaybeDestroy(photo: Photo): Boolean {
        if (!photo.hasBurnPolicy) return false

        val policy = DestructionPolicy.fromValue(photo.destructionPolicy)
        val now = System.currentTimeMillis()
        val newViewCount = photo.viewCount + 1

        val expiresAt = photo.expiresAt
        val maxViews = photo.maxViews
        val expired = when (policy) {
            DestructionPolicy.EXPIRE, DestructionPolicy.EXPIRE_AND_MAX_VIEWS ->
                expiresAt != null && now >= expiresAt

            else -> false
        }

        val viewsExceeded = when (policy) {
            DestructionPolicy.MAX_VIEWS, DestructionPolicy.EXPIRE_AND_MAX_VIEWS ->
                maxViews != null && newViewCount >= maxViews

            else -> false
        }

        if (expired || viewsExceeded) {
            photoRepository.safeDeletePhoto(photo)
            return true
        }

        photoRepository.update(photo.copy(viewCount = newViewCount))
        return false
    }

    fun remainingViews(photo: Photo): Int? {
        val max = photo.maxViews ?: return null
        return (max - photo.viewCount).coerceAtLeast(0)
    }
}
