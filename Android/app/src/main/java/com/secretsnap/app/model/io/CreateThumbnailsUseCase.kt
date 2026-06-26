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

package com.secretsnap.app.model.io

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import android.os.Build
import coil.request.ImageRequest
import coil.size.Size
import coil.transform.Transformation
import dagger.hilt.android.qualifiers.ApplicationContext
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.transcoding.domain.ImageStorage
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import timber.log.Timber
import java.io.File
import java.io.OutputStream
import javax.inject.Inject


/**
 * Maximum size of the thumbnail in pixels
 *
 * Don't increase this any further. High impact on gallery scroll performance.
 * This should be more than fine. We have 3 thumbnails each row.
 * On a 1080p screen, this means each thumbnail will be around 360px. So 512px is more than enough.
 */
private const val THUMBNAIL_SIZE = 512
private const val VIDEO_PREVIEW_SIZE = 720

/**
 * Use case to create all thumbnails for a photo or video.
 *
 * @since 1.7.2
 * @author Starry Shivam
 */
class CreateThumbnailsUseCase @Inject constructor(
    @ApplicationContext private val context: Context,
    private val imageStorage: ImageStorage,
    private val vaultFileStorage: VaultFileStorage,
) {

    /**
     * @param photo The photo object for which the thumbnail is to be created.
     * @param data The data for the photo. May be ByteArray, File, or system Uri
     */
    suspend operator fun invoke(photo: Photo, data: Any?): Result<Unit> =
        withContext(Dispatchers.IO) {
            val thumbnailResult = createSquareThumbnail(photo, data)

            if (photo.type.isVideo) {
                createVideoPreview(photo, data)
                    .onFailure { error ->
                        Timber.w(error, "Video preview generation failed for ${photo.uuid}")
                    }
            }

            thumbnailResult
        }

    private suspend fun createSquareThumbnail(photo: Photo, data: Any?): Result<Unit> {
        val outputStream = vaultFileStorage.openEncryptedOutput(photo.internalThumbnailFileName)
            ?: return Result.failure(Exception("thumbnail output stream is null"))

        val thumbnailRequest = ImageRequest.Builder(context)
            .data(data)
            .size(THUMBNAIL_SIZE)
            .transformations(CenterCropTransformation)
            .allowHardware(false)
            .build()

        val coilResult = imageStorage.execAndWrite(
            imageRequest = thumbnailRequest,
            outputStream = outputStream,
            compressionPercent = 40,
        )

        if (coilResult.isSuccess) return coilResult

        if (photo.type.isVideo) {
            val videoFile = data as? File ?: return coilResult
            vaultFileStorage.deleteEncryptedFile(photo.internalThumbnailFileName)
            val retryStream = vaultFileStorage.openEncryptedOutput(photo.internalThumbnailFileName)
                ?: return coilResult
            return writeVideoFrameJpeg(videoFile, retryStream, THUMBNAIL_SIZE, 40)
        }

        if (data is File) {
            vaultFileStorage.deleteEncryptedFile(photo.internalThumbnailFileName)
            val retryStream = vaultFileStorage.openEncryptedOutput(photo.internalThumbnailFileName)
                ?: return coilResult
            return writeImageThumbnailJpeg(data, retryStream, THUMBNAIL_SIZE, 40)
        }

        return coilResult
    }

    private suspend fun createVideoPreview(photo: Photo, data: Any?): Result<Unit> {
        val outputStream = vaultFileStorage.openEncryptedOutput(photo.internalVideoPreviewFileName)
            ?: return Result.failure(Exception("video preview output stream is null"))

        val videoPreviewRequest = ImageRequest.Builder(context)
            .data(data)
            .size(VIDEO_PREVIEW_SIZE)
            .allowHardware(false)
            .build()

        val coilResult = imageStorage.execAndWrite(
            imageRequest = videoPreviewRequest,
            outputStream = outputStream,
            compressionPercent = 90,
        )

        if (coilResult.isSuccess) return coilResult

        val videoFile = data as? File ?: return coilResult
        vaultFileStorage.deleteEncryptedFile(photo.internalVideoPreviewFileName)
        val retryStream = vaultFileStorage.openEncryptedOutput(photo.internalVideoPreviewFileName)
            ?: return coilResult
        return writeVideoFrameJpeg(videoFile, retryStream, VIDEO_PREVIEW_SIZE, 90)
    }

    private fun writeImageThumbnailJpeg(
        imageFile: File,
        outputStream: OutputStream,
        maxSizePx: Int,
        quality: Int,
    ): Result<Unit> {
        // 防御性: 文件可能在拍照返回与入库之间被 OEM 后台清掉
        if (!imageFile.exists() || imageFile.length() <= 0L) {
            return Result.failure(IllegalStateException("Capture file missing or empty"))
        }
        return try {
            // API 1+ BitmapFactory.decodeFile; inJustDecodeBounds 不分配像素内存
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(imageFile.absolutePath, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                return Result.failure(IllegalStateException("Invalid image bounds"))
            }

            val sampleSize = calculateInSampleSize(bounds.outWidth, bounds.outHeight, maxSizePx)
            val decodeOptions = BitmapFactory.Options().apply {
                inSampleSize = sampleSize
                // API 1+ RGB_565 在低 RAM 机型 (小米 1G/2G) 仍能 OOM 失败, runCatching 兜底
                inPreferredConfig = Bitmap.Config.RGB_565
            }
            var bitmap = BitmapFactory.decodeFile(imageFile.absolutePath, decodeOptions)
                ?: return Result.failure(IllegalStateException("Bitmap decode failed"))

            bitmap = centerCropSquare(scaleToMaxEdge(bitmap, maxSizePx))
            runCatching {
                outputStream.use { out ->
                    bitmap.compress(Bitmap.CompressFormat.JPEG, quality, out)
                }
            }.onFailure { error ->
                Timber.w(error, "compress failed for ${imageFile.absolutePath}")
                return Result.failure(error)
            }
            bitmap.recycle()
            Result.success(Unit)
        } catch (e: Throwable) {
            Result.failure(e)
        }
    }

    private fun calculateInSampleSize(width: Int, height: Int, maxSizePx: Int): Int {
        var sampleSize = 1
        val maxDim = maxOf(width, height)
        while (maxDim / sampleSize > maxSizePx * 2) {
            sampleSize *= 2
        }
        return sampleSize
    }

    private fun centerCropSquare(bitmap: Bitmap): Bitmap {
        val minDim = minOf(bitmap.width, bitmap.height)
        if (bitmap.width == minDim && bitmap.height == minDim) return bitmap
        val startX = (bitmap.width - minDim) / 2
        val startY = (bitmap.height - minDim) / 2
        val cropped = Bitmap.createBitmap(bitmap, startX, startY, minDim, minDim)
        if (cropped !== bitmap) bitmap.recycle()
        return cropped
    }

    private fun writeVideoFrameJpeg(
        videoFile: File,
        outputStream: OutputStream,
        maxSizePx: Int,
        quality: Int,
    ): Result<Unit> {
        // MediaMetadataRetriever 来自 API 10, 仍受 OEM 解码器差异影响
        // 部分华为/三星设备在 4K 视频下会 OOM, 必须包 try/catch
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(videoFile.absolutePath)
            val frame = retriever.getFrameAtTime(
                0,
                MediaMetadataRetriever.OPTION_CLOSEST_SYNC,
            ) ?: return Result.failure(IllegalStateException("no video frame"))

            val scaled = scaleToMaxEdge(frame, maxSizePx)
            if (scaled !== frame) frame.recycle()

            runCatching {
                outputStream.use { out ->
                    scaled.compress(Bitmap.CompressFormat.JPEG, quality, out)
                }
            }.onFailure { error ->
                Timber.w(error, "video frame compress failed")
                return Result.failure(error)
            }
            scaled.recycle()
            Result.success(Unit)
        } catch (e: Throwable) {
            Result.failure(e)
        } finally {
            // 必须释放, 否则 native 资源会泄漏 → 多次拍摄后 OOM
            runCatching { retriever.release() }
        }
    }

    private fun scaleToMaxEdge(bitmap: Bitmap, maxSizePx: Int): Bitmap {
        val maxEdge = maxOf(bitmap.width, bitmap.height)
        if (maxEdge <= maxSizePx) return bitmap

        val scale = maxSizePx.toFloat() / maxEdge
        val width = (bitmap.width * scale).toInt().coerceAtLeast(1)
        val height = (bitmap.height * scale).toInt().coerceAtLeast(1)
        // API 1+: 该方法在低 RAM 设备上偶发 OOM, runCatching 在外层兜底
        return Bitmap.createScaledBitmap(bitmap, width, height, true)
    }
}

object CenterCropTransformation : Transformation {

    override val cacheKey: String = javaClass.name

    override suspend fun transform(input: Bitmap, size: Size): Bitmap {
        val minDim = minOf(input.width, input.height)
        val startX = (input.width - minDim) / 2
        val startY = (input.height - minDim) / 2

        return Bitmap.createBitmap(input, startX, startY, minDim, minDim)
    }
}
