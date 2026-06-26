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

package com.secretsnap.app.model.repositories

import android.net.Uri
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.VaultDataStore
import com.secretsnap.app.model.database.dao.AlbumDao
import com.secretsnap.app.model.database.dao.PhotoDao
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.io.CreateThumbnailsUseCase
import com.secretsnap.app.sort.domain.Sort
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import timber.log.Timber
import java.io.InputStream
import javax.inject.Inject


/**
 * Repository for [Photo].
 * Uses [PhotoDao] and accesses the filesystem to read and write encrypted photos.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
class PhotoRepository @Inject constructor(
    private val vaultDataStore: VaultDataStore,
    private val vaultFileStorage: VaultFileStorage,
    private val createThumbnail: CreateThumbnailsUseCase,
) {

    private val photoDao: PhotoDao
        get() = vaultDataStore.photoDao

    private val albumDao: AlbumDao
        get() = vaultDataStore.albumDao

    // region DATABASE

    suspend fun insert(photo: Photo) = photoDao.insert(photo)

    suspend fun update(photo: Photo) = photoDao.update(photo)

    private suspend fun delete(photo: Photo) = photoDao.delete(photo)

    suspend fun deleteAll() = photoDao.deleteAll()

    suspend fun get(uuid: String) = photoDao.get(uuid)

    suspend fun findAllPhotosByImportDateDesc() = photoDao.findAllPhotosByImportDateDesc()

    fun observeAll(sort: Sort) = photoDao.observeAllSorted(sort)

    suspend fun countAll() = photoDao.countAll()

    // endregion

    // region IO

    /**
     * Writes and encrypts [source] into internal storage and persists [photo].
     * Used by private transfer receive and other in-app ingestion paths.
     */
    suspend fun createPhotoFromStream(
        photo: Photo,
        source: InputStream,
        origUri: Uri? = null,
        thumbnailSource: Any? = null,
    ): Boolean = safeCreatePhoto(photo, source, origUri, thumbnailSource)

    private suspend fun safeCreatePhoto(
        photo: Photo,
        source: InputStream?,
        origUri: Uri? = null,
        thumbnailSource: Any? = null,
    ): Boolean {
        val fileLen = createPhotoFile(photo, source)
        var success = fileLen != -1L

        if (success) {
            photo.size = fileLen

            val thumbData = origUri ?: thumbnailSource
            if (thumbData != null) {
                createThumbnail(photo, thumbData).onFailure { error ->
                    Timber.w(error, "Thumbnail generation failed for ${photo.uuid}")
                }
            }

            val photoId = insert(photo)
            success = photoId != -1L
        }

        if (!success) {
            deleteInternalPhotoData(photo)
        }

        return success
    }

    suspend fun createPhotoFile(photo: Photo, source: InputStream?): Long = withContext(Dispatchers.IO) {
        // 强制在 IO 调度器执行, 防止调用方遗漏 Dispatcher 切换导致主线程写文件
        // (历史 Issue: OEM 低端机主线程 copyTo() 会触发 StrictMode disk read/write 警告)
        return@withContext try {
            if (source == null) return@withContext -1L
            val tmpStream = vaultFileStorage.openEncryptedAtomicOutput(photo.internalFileName)
                ?: return@withContext -1L
            // Copy + encrypt into the .tmp stream, then commit (rename) atomically.
            // The previous implementation wrote directly to the target file — any
            // mid-write crash (MIUI background kill, OOM, low storage) would leave
            // a half-encrypted file behind and brick the vault until manual cleanup.
            val bytesCopied = tmpStream.use { encryptedDestination ->
                source.copyTo(encryptedDestination)
            }
            val committed = vaultFileStorage.commitEncryptedAtomicOutput(photo.internalFileName)
            if (!committed) {
                vaultFileStorage.abortEncryptedAtomicOutput(photo.internalFileName)
                return@withContext -1L
            }
            bytesCopied
        } catch (e: Throwable) {
            // Best-effort cleanup so .tmp doesn't accumulate after crashes.
            vaultFileStorage.abortEncryptedAtomicOutput(photo.internalFileName)
            Timber.e(e, "Error while writing file")
            -1L
        }
    }

    suspend fun safeDeletePhoto(photo: Photo): Boolean {
        val deletedElements = delete(photo)
        val success = deletedElements > 0

        if (success) {
            deleteInternalPhotoData(photo)
            albumDao.unlink(photo.uuid)
        }

        return success
    }

    fun deleteInternalPhotoData(photo: Photo): Boolean =
        vaultFileStorage.deleteEncryptedFile(photo.internalFileName)
            && vaultFileStorage.deleteEncryptedFile(photo.internalThumbnailFileName)
            && (!photo.type.isVideo || vaultFileStorage.deleteEncryptedFile(photo.internalVideoPreviewFileName))

    // endregion
}
