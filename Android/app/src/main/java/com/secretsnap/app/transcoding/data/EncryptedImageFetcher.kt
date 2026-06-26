/*
 *   Copyright 2020-2026 Leon Latsch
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

package com.secretsnap.app.transcoding.data

import android.content.Context
import android.graphics.ImageDecoder
import android.graphics.Movie
import android.os.Build
import android.os.Build.VERSION_CODES
import coil.decode.DataSource
import coil.decode.ImageSource
import coil.drawable.MovieDrawable
import coil.fetch.DrawableResult
import coil.fetch.FetchResult
import coil.fetch.Fetcher
import coil.fetch.SourceResult
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.entity.PhotoType
import com.secretsnap.app.model.database.entity.internalVideoPreviewFileName
import com.secretsnap.app.transcoding.compose.model.EncryptedImageRequestData
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okio.BufferedSource
import okio.buffer
import okio.source
import timber.log.Timber
import java.io.ByteArrayInputStream
import java.io.IOException
import java.io.InputStream
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine

/**
 * Coil image fetcher decrypting the image on the fly while rendering.
 *
 * Used for displaying encrypted images.
 *
 * ## Compatibility
 * - API 28 (minSdk): falls back to [Movie.decodeStream] (deprecated since API 21, still works).
 * - API 31+ (S+): uses [ImageDecoder.decodeDrawable] which is hardware accelerated.
 * - API 33+ (T+): callers must hold `POST_NOTIFICATIONS` when this fetcher is used by
 *   a foregrounded Coil image load attached to a notification. (Not required for
 *   in-app rendering.)
 */
class EncryptedImageFetcher(
    private val vaultFileStorage: VaultFileStorage,
    private val requestData: EncryptedImageRequestData,
    private val context: Context,
) : Fetcher {

    override suspend fun fetch(): FetchResult? = withContext(Dispatchers.IO) {
        // Defensive: vault may have been reset between request and execution.
        val resolved = runCatching { openEncryptedSource(requestData.internalFileName) }
            .onFailure { Timber.w(it, "resolveEncryptedSource failed") }
            .getOrNull()
            ?: return@withContext null

        try {
            useResolvedSource(resolved)
        } catch (t: Throwable) {
            // Coil expects null on terminal failure so it can fall back to error drawable.
            runCatching { resolved.stream.close() }
            Timber.w(t, "Encrypted image fetch failed for ${requestData.internalFileName}")
            null
        }
    }

    private suspend fun useResolvedSource(resolved: ResolvedSource): FetchResult {
        val mimeType = resolved.mimeType
        val isAnimated = mimeType == PhotoType.GIF.mimeType || mimeType == PhotoType.WEBP.mimeType

        return if (isAnimated && requestData.playAnimation) {
            // Animated drawables are fully buffered in memory by Coil; safe to drain here.
            val drawable = decodeAnimatedImage(resolved.stream)
            DrawableResult(
                drawable = drawable,
                isSampled = false,
                dataSource = DataSource.MEMORY,
            )
        } else {
            SourceResult(
                source = ImageSource(
                    source = resolved.stream.toBufferedSource(),
                    context = context,
                ),
                mimeType = mimeType,
                DataSource.MEMORY,
            )
        }
    }

    private data class ResolvedSource(
        val stream: InputStream,
        val mimeType: String,
    )

    /**
     * Resolves encrypted vault files for gallery display.
     * Never loads full video/audio originals into memory — only .tn / .vp JPEG derivatives.
     */
    private fun openEncryptedSource(fileName: String): ResolvedSource? {
        vaultFileStorage.openEncryptedInput(fileName)?.let { stream ->
            return ResolvedSource(stream, mimeTypeForVaultFile(fileName, requestData.mimeType))
        }

        if (!fileName.endsWith(".tn")) return null

        val encryptedOriginal = fileName.removeSuffix(".tn")
        val isVideo = requestData.mimeType.startsWith("video/")
        val isAudio = requestData.mimeType.startsWith("audio/")

        if (isVideo) {
            val previewName = internalVideoPreviewFileName(
                encryptedOriginal.removeSuffix(".crypt"),
            )
            vaultFileStorage.openEncryptedInput(previewName)?.let { stream ->
                return ResolvedSource(stream, "image/jpeg")
            }
            return null
        }

        if (isAudio) return null

        // Never load full-resolution originals as a grid thumbnail fallback (OOM risk).
        return null
    }

    private fun mimeTypeForVaultFile(fileName: String, fallback: String): String = when {
        fileName.endsWith(".tn") || fileName.endsWith(".vp") -> "image/jpeg"
        else -> fallback
    }

    /**
     * Read the entire stream into memory.
     * Caller is responsible for stream lifecycle (already wrapped in use / try-finally above).
     */
    private suspend fun InputStream.toBufferedSource(): BufferedSource {
        val rawBytes = readBytesSafely()
        return ByteArrayInputStream(rawBytes).source().buffer()
    }

    private suspend fun InputStream.readBytesSafely(): ByteArray =
        withContext(Dispatchers.IO) {
            try {
                use { it.readBytes() }
            } catch (e: IOException) {
                Timber.w(e, "readBytesSafely failed")
                ByteArray(0)
            }
        }

    /**
     * Decode animated drawable. Uses [ImageDecoder] on API 31+ and falls back to
     * the deprecated [Movie.decodeStream] on older devices.
     */
    private fun decodeAnimatedImage(inputStream: InputStream): android.graphics.drawable.Drawable =
        if (Build.VERSION.SDK_INT >= VERSION_CODES.S) {
            val bytes = inputStream.use { it.readBytes() }
            val source = ImageDecoder.createSource(bytes)
            ImageDecoder.decodeDrawable(source)
        } else {
            // Movie.decodeStream is deprecated since API 21 but still functional. Safe on minSdk 28.
            @Suppress("DEPRECATION")
            val movie = Movie.decodeStream(inputStream)
                ?: throw IOException("Failed to decode animated image")
            MovieDrawable(movie)
        }
}

/**
 * Read an [InputStream] into a [ByteArray] using coroutine suspension instead of
 * blocking the calling thread.
 *
 * This is kept for callers that cannot use [InputStream.use] with a blocking
 * `readBytes()` directly (e.g. older WebRTC call sites).
 *
 * On any failure the coroutine is resumed with the exception so callers can decide
 * how to handle it (the previous implementation was also responsible for closing the
 * stream; this version does not — use [InputStream.use] when possible).
 */
suspend fun InputStream.readBytesSuspending(): ByteArray = suspendCoroutine { continuation ->
    try {
        val bytes = readBytes()
        continuation.resume(bytes)
    } catch (e: Exception) {
        continuation.resumeWithException(e)
    }
}
