/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.duplicate

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.database.entity.PhotoType
import java.security.MessageDigest
import javax.inject.Inject
import javax.inject.Singleton
import kotlin.math.max

@Singleton
class DuplicatePhotoService @Inject constructor(
    private val vaultFileStorage: VaultFileStorage,
) {

    suspend fun findExactDuplicates(
        photos: List<Photo>,
        onProgress: ((Float, String) -> Unit)? = null,
    ): List<DuplicateGroup> {
        val candidates = photos.filter { it.type != PhotoType.UNDEFINED }
        if (candidates.size <= 1) return emptyList()

        val hashBuckets = LinkedHashMap<String, MutableList<Photo>>()
        candidates.forEachIndexed { index, photo ->
            onProgress?.invoke(
                (index + 1).toFloat() / candidates.size,
                "${index + 1} / ${candidates.size}",
            )
            val data = readDecryptedBytes(photo) ?: return@forEachIndexed
            val hash = sha256Hex(data)
            hashBuckets.getOrPut(hash) { mutableListOf() }.add(photo)
        }

        return hashBuckets.values
            .filter { it.size > 1 }
            .map { DuplicateGroup(items = it) }
            .sortedByDescending { it.removable.size }
    }

    suspend fun findSimilarPhotos(
        photos: List<Photo>,
        threshold: Int = 12,
        onProgress: ((Float, String) -> Unit)? = null,
    ): List<DuplicateGroup> {
        val images = photos.filter { !it.type.isVideo && it.type != PhotoType.UNDEFINED && it.type != PhotoType.GIF }
        if (images.size <= 1) return emptyList()

        val hashed = mutableListOf<Pair<Photo, ULong>>()
        images.forEachIndexed { index, photo ->
            onProgress?.invoke(
                (index + 1).toFloat() / images.size,
                "${index + 1} / ${images.size}",
            )
            val bitmap = fingerprintBitmap(photo) ?: return@forEachIndexed
            val hash = differenceHash(bitmap) ?: return@forEachIndexed
            hashed.add(photo to hash)
        }

        if (hashed.size <= 1) return emptyList()

        val parent = IntArray(hashed.size) { it }
        fun find(i: Int): Int {
            if (parent[i] != i) parent[i] = find(parent[i])
            return parent[i]
        }
        fun union(a: Int, b: Int) {
            val ra = find(a)
            val rb = find(b)
            if (ra != rb) parent[rb] = ra
        }

        for (i in hashed.indices) {
            for (j in i + 1 until hashed.size) {
                if (hammingDistance(hashed[i].second, hashed[j].second) <= threshold) {
                    union(i, j)
                }
            }
        }

        val clusters = mutableMapOf<Int, MutableList<Photo>>()
        for (i in hashed.indices) {
            clusters.getOrPut(find(i)) { mutableListOf() }.add(hashed[i].first)
        }

        return clusters.values
            .filter { it.size > 1 }
            .map { DuplicateGroup(items = it) }
            .sortedByDescending { it.removable.size }
    }

    private fun readDecryptedBytes(photo: Photo): ByteArray? =
        runCatching {
            vaultFileStorage.openEncryptedInput(photo.internalFileName)?.use { it.readBytes() }
        }.getOrNull()

    private fun readThumbnailBytes(photo: Photo): ByteArray? =
        runCatching {
            vaultFileStorage.openEncryptedInput(photo.internalThumbnailFileName)?.use { it.readBytes() }
        }.getOrNull()

    private fun fingerprintBitmap(photo: Photo): Bitmap? {
        readThumbnailBytes(photo)?.let { thumb ->
            BitmapFactory.decodeByteArray(thumb, 0, thumb.size)?.let { return downscale(it, 320) }
        }
        if (photo.type.isVideo) return null
        val data = readDecryptedBytes(photo) ?: return null
        return BitmapFactory.decodeByteArray(data, 0, data.size)?.let { downscale(it, 320) }
    }

    private fun downscale(bitmap: Bitmap, maxSide: Int): Bitmap {
        val width = bitmap.width
        val height = bitmap.height
        if (max(width, height) <= maxSide) return bitmap
        val scale = maxSide.toFloat() / max(width, height)
        val newWidth = (width * scale).toInt().coerceAtLeast(1)
        val newHeight = (height * scale).toInt().coerceAtLeast(1)
        return Bitmap.createScaledBitmap(bitmap, newWidth, newHeight, true)
    }

    private fun differenceHash(bitmap: Bitmap): ULong? {
        val width = 9
        val height = 8
        val scaled = Bitmap.createScaledBitmap(bitmap, width, height, true)
        val gray = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(gray)
        val paint = Paint().apply {
            colorFilter = ColorMatrixColorFilter(ColorMatrix().apply { setSaturation(0f) })
        }
        canvas.drawBitmap(scaled, 0f, 0f, paint)

        var hash = 0uL
        var bitIndex = 0
        for (y in 0 until height) {
            for (x in 0 until width - 1) {
                if (bitIndex >= 64) break
                val left = gray.getPixel(x, y) and 0xFF
                val right = gray.getPixel(x + 1, y) and 0xFF
                if (left > right) {
                    hash = hash or (1uL shl bitIndex)
                }
                bitIndex++
            }
        }
        scaled.recycle()
        gray.recycle()
        return hash
    }

    private fun hammingDistance(a: ULong, b: ULong): Int = (a xor b).countOneBits()

    private fun sha256Hex(data: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(data)
        return digest.joinToString("") { "%02x".format(it) }
    }
}
