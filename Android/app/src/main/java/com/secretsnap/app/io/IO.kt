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

package com.secretsnap.app.io

import android.content.ContentResolver
import android.content.ContentUris
import android.content.Context
import android.net.Uri
import android.provider.MediaStore
import androidx.documentfile.provider.DocumentFile
import dagger.hilt.android.qualifiers.ApplicationContext
import timber.log.Timber
import java.io.BufferedInputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.zip.ZipEntry
import java.util.zip.ZipInputStream
import java.util.zip.ZipOutputStream
import javax.inject.Inject
import javax.inject.Singleton
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine

@Singleton
class IO @Inject constructor(
    @ApplicationContext val context: Context,
) {
    val zip = Zip(context)

    class Zip(private val context: Context) {
        fun openZipInput(uri: Uri): ZipInputStream {
            val inputStream = try {
                context.contentResolver.openInputStream(uri)
            } catch (e: IOException) {
                Timber.Forest.d("Error opening zip at: $uri $e")
                null
            }

            return if (inputStream != null) {
                ZipInputStream(BufferedInputStream(inputStream))
            } else {
                error("Could not open zip file at $uri")
            }
        }

        fun openZipOutput(uri: Uri): ZipOutputStream {
            val out = context.contentResolver.openOutputStream(uri)
            return ZipOutputStream(out)
        }

        suspend fun writeZipEntry(
            filename: String,
            input: InputStream,
            zipOutputStream: ZipOutputStream,
        ): Result<Unit> = suspendCoroutine { continuation ->
            try {
                val entry = ZipEntry(filename)
                zipOutputStream.putNextEntry(entry)

                val bytesWritten = input.copyTo(zipOutputStream)
                input.close()
                zipOutputStream.closeEntry()

                if (bytesWritten <= 0) {
                    throw IOException("Failed writing bytes to zip entry for: $filename. Copied bytes: $bytesWritten")
                }

                continuation.resume(Result.success(Unit))
            } catch (e: IOException) {
                Timber.Forest.e(e, "Error writing zip entry for $filename")
                continuation.resume(Result.failure(e))
            }
        }
    }

    fun getFileName(uri: Uri): String? = try {
        val projection = arrayOf(MediaStore.MediaColumns.DISPLAY_NAME)
        context.contentResolver.query(uri, projection, null, null, null)?.use {
            if (it.moveToFirst()) {
                return it.getString(0)

            }
        }
        null
    } catch (e: SecurityException) {
        null
    }

    fun getFileSize(uri: Uri): Long {
        context.contentResolver.openFileDescriptor(uri, "r")?.use {
            return it.statSize
        }

        return -1L
    }

    suspend fun copy(
        input: InputStream,
        output: OutputStream
    ): Result<Long> = suspendCoroutine { continuation ->
        try {
            val bytesWritten = input.copyTo(output, bufferSize = 8192)
            output.flush()
            output.close()

            continuation.resume(Result.success(bytesWritten))
        } catch (e: Exception) {
            continuation.resume(Result.failure(e))
        }
    }

    fun openFileInput(fileUri: Uri): InputStream? =
        try {
            context.contentResolver.openInputStream(fileUri)
        } catch (e: Exception) {
            Timber.Forest.e("Error opening external file at $fileUri: $e")
            null
        }

    fun openFileOutput(
        contentResolver: ContentResolver,
        filename: String,
        mimeType: String,
        destinationUri: Uri
    ): OutputStream? {
        return try {
            DocumentFile.fromTreeUri(context, destinationUri)?.let { dir ->
                val newFile = dir.createFile(mimeType, filename)
                newFile?.uri?.let { contentResolver.openOutputStream(it) }
            }
        } catch (e: IOException) {
            Timber.Forest.e("Error opening external file at $destinationUri: $e")
            null
        }
    }

    fun deleteFile(fileUri: Uri): Boolean? {
        // Decide deletion strategy based on the URI's authority so the original
        // entry is actually removed from the system gallery (MediaStore) and not
        // just from the SAF tree node the picker returned.
        return try {
            val authority = fileUri.authority.orEmpty()
            val deleted = when {
                // MediaStore image / video Uris (e.g. content://media/external/images/123).
                authority == "media" -> deleteViaMediaStore(fileUri)
                // SAF single-document Uris (primary or volume external storage).
                authority.endsWith(".documents") -> {
                    DocumentFile.fromSingleUri(context, fileUri)?.delete() == true
                }
                // Unknown scheme: fall back to DocumentFile.
                else -> DocumentFile.fromSingleUri(context, fileUri)?.delete() == true
            }

            // Notify the system so the gallery app refreshes its view immediately.
            if (deleted) {
                context.contentResolver.notifyChange(fileUri, null)
            }
            deleted
        } catch (e: SecurityException) {
            Timber.Forest.e("No permission to delete $fileUri: $e")
            null
        } catch (e: IOException) {
            Timber.Forest.e("Error deleting external file at $fileUri: $e")
            null
        }
    }

    private fun deleteViaMediaStore(uri: Uri): Boolean {
        // Try resolving the URI against MediaStore's well-known collections so the
        // OS can apply the correct permission / scoping rules for the item.
        val resolver = context.contentResolver
        val candidates = listOfNotNull(
            runCatching { resolver.canonicalize(uri) }.getOrNull(),
            uri,
        )
        for (candidate in candidates) {
            val rows = runCatching {
                resolver.delete(candidate, null, null)
            }.getOrDefault(-1)
            if (rows > 0) return true
        }
        // As a last resort, if the URI carries a numeric id, target the canonical
        // MediaStore.Images / MediaStore.Video collection directly.
        val id = uri.lastPathSegment?.toLongOrNull() ?: return false
        val collection = when {
            uri.toString().contains("/video") -> MediaStore.Video.Media.EXTERNAL_CONTENT_URI
            else -> MediaStore.Images.Media.EXTERNAL_CONTENT_URI
        }
        val target = ContentUris.withAppendedId(collection, id)
        return runCatching { resolver.delete(target, null, null) > 0 }.getOrDefault(false)
    }
}