/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.security

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import androidx.lifecycle.ProcessLifecycleOwner
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken
import com.secretsnap.app.R
import com.secretsnap.app.security.permissions.AppPermissions
import com.secretsnap.app.security.permissions.PermissionGuard
import com.secretsnap.app.settings.data.Config
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeout
import java.io.File
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton

data class IntrusionRecord(
    val id: String = UUID.randomUUID().toString(),
    val capturedAtMillis: Long = System.currentTimeMillis(),
    val imageFileName: String? = null,
    val note: String? = null,
) {
    val hasPhoto: Boolean
        get() = imageFileName != null
}

@Singleton
class IntrusionAlertService @Inject constructor(
    @ApplicationContext private val context: Context,
    private val config: Config,
    private val gson: Gson,
    private val appScope: CoroutineScope,
) {
    private val storageDir: File
        get() = File(context.filesDir, "intrusion_alerts").apply { mkdirs() }

    private val indexFile: File
        get() = File(storageDir, "index.json")

    fun loadRecords(): List<IntrusionRecord> {
        if (!indexFile.exists()) return emptyList()
        return runCatching {
            val type = object : TypeToken<List<IntrusionRecord>>() {}.type
            gson.fromJson<List<IntrusionRecord>>(indexFile.readText(), type) ?: emptyList()
        }.getOrDefault(emptyList()).sortedByDescending { it.capturedAtMillis }
    }

    fun performLaunchMaintenance() {
        enforceRetentionPolicy()
        cleanupOrphanImages()
    }

    fun recordFailedUnlockIfEnabled(lifecycleOwner: LifecycleOwner? = null) {
        if (!config.securityIntrusionAlertEnabled) return
        val note = context.getString(R.string.intrusion_note_password_failed)
        val record = appendRecord(imageFileName = null, note = note)
        appScope.launch {
            delay(IntrusionRetentionPolicy.CAMERA_WARMUP_MILLIS)
            attachPhotoIfPossible(record.id, lifecycleOwner)
        }
    }

    fun deleteRecord(id: String) {
        val records = loadRecords()
        records.firstOrNull { it.id == id }?.imageFileName?.let { deleteImageFile(it) }
        persist(records.filterNot { it.id == id })
    }

    fun deleteAll() {
        loadRecords().forEach { record ->
            record.imageFileName?.let { deleteImageFile(it) }
        }
        if (indexFile.exists()) indexFile.delete()
    }

    fun imageFile(record: IntrusionRecord): File? {
        val name = record.imageFileName ?: return null
        val file = File(storageDir, name)
        return file.takeIf { it.exists() }
    }

    private suspend fun attachPhotoIfPossible(recordId: String, lifecycleOwner: LifecycleOwner?) {
        // Permission check is mandatory: on MIUI the camera permission can be
        // revoked silently when the process is killed in background. We don't
        // throw — we silently drop the photo attachment. The intrusion record
        // is preserved so the user still sees the failed-unlock event.
        if (!PermissionGuard.hasPermission(context, AppPermissions.camera)) return

        val owner = lifecycleOwner ?: ProcessLifecycleOwner.get()
        val imageData = runCatching {
            withTimeout(IntrusionRetentionPolicy.CAMERA_CAPTURE_TIMEOUT_MILLIS) {
                IntrusionCameraCapture.captureFrontPhotoJPEG(context, owner)
            }
        }.getOrNull() ?: return

        val fileName = "$recordId.jpg"
        val file = File(storageDir, fileName)
        runCatching {
            file.writeBytes(imageData)
            updateRecord(recordId, fileName)
        }
    }

    private fun appendRecord(imageFileName: String?, note: String?): IntrusionRecord {
        val records = loadRecords().toMutableList()
        val record = IntrusionRecord(imageFileName = imageFileName, note = note)
        records.add(0, record)
        persist(enforceRetentionLimits(records))
        return record
    }

    private fun updateRecord(id: String, imageFileName: String) {
        val records = loadRecords().map { record ->
            if (record.id == id) record.copy(imageFileName = imageFileName) else record
        }
        persist(records)
    }

    private fun deleteImageFile(fileName: String) {
        File(storageDir, fileName).delete()
    }

    private fun persist(records: List<IntrusionRecord>) {
        indexFile.writeText(gson.toJson(records))
    }

    private fun enforceRetentionPolicy() {
        val records = loadRecords()
        val trimmed = enforceRetentionLimits(records)
        if (trimmed.size != records.size) {
        val trimmedIds = trimmed.map { it.id }.toSet()
            val removed = records.filterNot { it.id in trimmedIds }
            removed.forEach { it.imageFileName?.let(::deleteImageFile) }
            persist(trimmed)
        }
    }

    private fun enforceRetentionLimits(records: List<IntrusionRecord>): List<IntrusionRecord> {
        val cutoff = System.currentTimeMillis() - IntrusionRetentionPolicy.MAX_RECORD_AGE_MILLIS
        return records
            .filter { it.capturedAtMillis >= cutoff }
            .take(IntrusionRetentionPolicy.MAX_RECORD_COUNT)
    }

    private fun cleanupOrphanImages() {
        val referenced = loadRecords()
            .mapNotNull { it.imageFileName }
            .toSet()
        storageDir.listFiles()?.forEach { file ->
            if (file.name != indexFile.name && file.name !in referenced) {
                file.delete()
            }
        }
    }
}
