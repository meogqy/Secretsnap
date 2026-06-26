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

import android.app.Application
import android.content.Context
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.crypto.CryptoEngine
import com.secretsnap.app.encryption.domain.models.VaultScope
import okio.IOException
import timber.log.Timber
import java.io.File
import java.io.FileOutputStream
import javax.crypto.CipherInputStream
import javax.crypto.CipherOutputStream
import javax.inject.Inject

class VaultFileStorage @Inject constructor(
    private val sessionRepository: SessionRepository,
    private val cryptoEngine: CryptoEngine,
    private val app: Application,
) {
    fun openEncryptedInput(filename: String): CipherInputStream? = try {
        val session = sessionRepository.require()
        val input = app.openFileInput(scopedPath(filename))
        cryptoEngine.createDecryptStream(input, session)
    } catch (e: Exception) {
        Timber.e(e, "Failed to open encrypted input: $filename")
        null
    }

    fun openEncryptedOutput(fileName: String): CipherOutputStream? = try {
        val session = sessionRepository.require()
        ensureDirectoryExists(sessionRepository.vaultScope)
        val output = app.openFileOutput(scopedPath(fileName), Context.MODE_PRIVATE)
        cryptoEngine.createEncryptStream(output, session)
    } catch (e: Exception) {
        Timber.e(e, "Failed to open encrypted output: $fileName")
        null
    }

    /**
     * Open an encrypted output stream that writes to `<fileName>.tmp`. The
     * caller MUST invoke [commit] after successfully writing all bytes; if
     * anything goes wrong [abort] must be called to drop the partial file.
     *
     * This is the safe replacement for [openEncryptedOutput] when the caller
     * wants crash-safety — e.g. camera capture ingest, file receive. The
     * "write to .tmp, rename to target" pattern guarantees a half-written
     * file is never visible to subsequent reads.
     *
     * ## Failure modes handled
     *  - Process kill mid-write: `.tmp` is left behind; next open will
     *    detect via [hasPendingTmp] and the caller is expected to roll
     *    forward (currently a no-op — older file is gone).
     *  - Power loss: same as above; rename is atomic on the data partition.
     *  - Disk full: [abort] deletes the partial file.
     */
    fun openEncryptedAtomicOutput(fileName: String): CipherOutputStream? = try {
        val session = sessionRepository.require()
        ensureDirectoryExists(sessionRepository.vaultScope)
        val tmp = File(tmpPathFor(fileName))
        // Defensive cleanup of any leftover from a previous aborted run.
        if (tmp.exists()) tmp.delete()
        val fos = FileOutputStream(tmp)
        cryptoEngine.createEncryptStream(fos, session)
    } catch (e: Exception) {
        Timber.e(e, "Failed to open atomic encrypted output: $fileName")
        null
    }

    /**
     * Rename the committed `.tmp` file to its target. Idempotent — calling
     * twice on the same name is safe. Returns false if the tmp file does
     * not exist; callers should treat that as "nothing to commit".
     */
    fun commitEncryptedAtomicOutput(fileName: String): Boolean {
        val tmp = File(tmpPathFor(fileName))
        if (!tmp.exists()) return false
        val target = File(resolvePath(fileName).absolutePath)
        val parent = target.parentFile
        if (parent != null && !parent.exists()) parent.mkdirs()
        val ok = tmp.renameTo(target)
        if (!ok) {
            Timber.e("Atomic rename failed: ${tmp.absolutePath} -> ${target.absolutePath}")
        }
        return ok
    }

    /**
     * Discard a partially-written atomic file. Safe to call multiple times.
     */
    fun abortEncryptedAtomicOutput(fileName: String) {
        val tmp = File(tmpPathFor(fileName))
        runCatching { if (tmp.exists()) tmp.delete() }
            .onFailure { Timber.w(it, "Failed to delete tmp for $fileName") }
    }

    /**
     * True when a previous run crashed mid-write and left a `.tmp` behind.
     * Caller may surface a recovery dialog or simply delete it.
     */
    fun hasPendingTmp(fileName: String): Boolean = File(tmpPathFor(fileName)).exists()

    private fun tmpPathFor(fileName: String): String =
        "${resolvePath(fileName).absolutePath}.tmp"

    fun deleteEncryptedFile(fileName: String): Boolean {
        // Always clean up both the canonical file AND any leftover .tmp.
        val target = app.deleteFile(scopedPath(fileName))
        val tmp = File(tmpPathFor(fileName))
        if (tmp.exists()) tmp.delete()
        if (!target) {
            Timber.e("Error deleting internal file: $fileName")
        }

        return target
    }

    fun renameEncryptedFile(currentFileName: String, newFileName: String): Boolean {
        val currentFile = app.getFileStreamPath(scopedPath(currentFileName))
        val newFile = app.getFileStreamPath(scopedPath(newFileName))
        return currentFile.renameTo(newFile)
    }

    fun deleteAll(scope: VaultScope) {
        val directory = vaultDirectory(scope)
        if (directory.exists()) {
            directory.deleteRecursively()
        }
        if (scope == VaultScope.Decoy) {
            directory.mkdirs()
        }
    }

    fun resolvePath(fileName: String, scope: VaultScope = sessionRepository.vaultScope): File {
        return app.getFileStreamPath(scopedPath(fileName, scope))
    }

    private fun scopedPath(fileName: String, scope: VaultScope = sessionRepository.vaultScope): String {
        return when (scope) {
            VaultScope.Primary -> fileName
            VaultScope.Decoy -> "$DECOY_VAULT_DIR/$fileName"
        }
    }

    private fun vaultDirectory(scope: VaultScope): File {
        return when (scope) {
            VaultScope.Primary -> app.filesDir
            VaultScope.Decoy -> File(app.filesDir, DECOY_VAULT_DIR)
        }
    }

    private fun ensureDirectoryExists(scope: VaultScope) {
        if (scope == VaultScope.Decoy) {
            vaultDirectory(scope).mkdirs()
        }
    }

    companion object {
        const val DECOY_VAULT_DIR = "vault-decoy"
    }
}
