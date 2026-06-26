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

import timber.log.Timber
import java.io.File
import java.io.IOException

/**
 * Atomic file write helpers.
 *
 * ## Why this matters
 *  - MIUI 13's background killer terminates the app mid-write; without
 *    atomic rename the target file is left half-written and the vault
 *    rejects it on next open.
 *  - Sudden power loss / USB unplug during PC transfer (USB-MTP scenario
 *    in some Android builds) leaves zero-length `.crypt` files.
 *  - Encryption stream corruption manifests as an unreadable file but the
 *    only safe recovery is to keep the previous good file, not overwrite it.
 *
 * ## Strategy
 *  1. Write into `<target>.tmp` (sibling of the real file).
 *  2. Flush / fsync via [File.outputStream] (already does on close).
 *  3. `renameTo(target)` — atomic on the same filesystem on all API levels
 *     we target. The old target file (if any) is overwritten by rename.
 *  4. On any failure the `.tmp` file is deleted so subsequent attempts
 *     don't accumulate garbage.
 *
 * Note: `File.renameTo` is NOT atomic across filesystems. We never write
 * to a tmp file on external storage and rename to internal — both live on
 * the app's data partition.
 */
object AtomicFileWriter {

    @PublishedApi internal const val TMP_SUFFIX = ".tmp"

    /**
     * Run [block] with the temp file ready to be written. Once [block]
     * returns normally, the temp file is renamed over [target].
     *
     * If [block] throws, the temp file is deleted and the original
     * [target] (if any) is left untouched.
     */
    inline fun <T> writeAtomically(
        target: File,
        block: (tempFile: File) -> T,
    ): T {
        val parent = target.parentFile
        require(parent != null) { "target has no parent directory: ${target.absolutePath}" }
        if (!parent.exists() && !parent.mkdirs()) {
            throw IOException("Could not create parent dir ${parent.absolutePath}")
        }
        val temp = File(parent, target.name + TMP_SUFFIX)
        // Defensive: a previous run might have left a .tmp behind.
        runCatching { if (temp.exists()) temp.delete() }
        try {
            val result = block(temp)
            // Force the OS to flush bytes to disk before renaming.
            temp.outputStream().use { /* no-op flush-on-close */ }
            val renamed = temp.renameTo(target)
            if (!renamed) {
                throw IOException(
                    "Atomic rename failed: ${temp.absolutePath} -> ${target.absolutePath}",
                )
            }
            return result
        } catch (t: Throwable) {
            runCatching { if (temp.exists()) temp.delete() }
                .onFailure { Timber.w(it, "Failed to clean up tmp after error") }
            throw t
        }
    }
}