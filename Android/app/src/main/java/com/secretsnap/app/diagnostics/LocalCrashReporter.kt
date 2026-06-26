/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.diagnostics

import android.content.ContentValues
import android.content.Context
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import com.secretsnap.app.BuildConfig
import java.io.File
import java.io.PrintWriter
import java.io.StringWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Persists uncaught exceptions to **user-visible** locations so the user
 * can extract them with the stock file manager without root or adb.
 *
 * Why this matters on MIUI 13: the system file manager hides
 * `Android/data/com.secretsnap.app/` (Scoped Storage). Only the public
 * "Download" collection is reliably visible — including on builds where
 * MIUI's "文件管理" hides app-private folders entirely.
 *
 * ## Storage targets
 * 1. `filesDir/crash/` — internal, always writable.
 * 2. `Download/SecretSnap-crash/` via `MediaStore` — visible in the
 *    stock file manager under `下载/SecretSnap-crash/`, shareable
 *    straight to WeChat / e-mail.
 *
 * ## API level notes
 * - API 29+ (Q): use `MediaStore.Downloads` with `IS_PENDING=1` then
 *   flip to `IS_PENDING=0` to publish the file atomically.
 * - API 28 (P, our minSdk): fall back to writing to the public
 *   `Download/` directory directly. Legacy `WRITE_EXTERNAL_STORAGE`
 *   permission is granted by default for the debug build.
 *
 * Runs on the throwing thread, so all operations are synchronous and
 * must avoid allocating large buffers (a stack trace can be 50–200 KB).
 */
object LocalCrashReporter {
    private const val TAG = "LocalCrashReporter"
    private const val PUBLIC_SUBDIR = "SecretSnap-crash"

    fun install(context: Context) {
        if (!BuildConfig.DEBUG) return

        val appContext = context.applicationContext
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
            runCatching { writeCrashFile(appContext, thread, throwable) }
            previous?.uncaughtException(thread, throwable)
        }
    }

    private fun writeCrashFile(context: Context, thread: Thread, throwable: Throwable) {
        val stamp = SimpleDateFormat("yyyyMMdd-HHmmss", Locale.US).format(Date())
        val trace = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            throwable.stackTraceToString()
        } else {
            StringWriter().also { sw ->
                PrintWriter(sw).use { throwable.printStackTrace(it) }
            }.toString()
        }
        val body = buildString {
            appendLine("thread=${thread.name}")
            appendLine("time=$stamp")
            appendLine("device=${Build.MANUFACTURER} ${Build.MODEL} miui=${Build.VERSION.INCREMENTAL}")
            appendLine("sdk=${Build.VERSION.SDK_INT}")
            appendLine("abi=${Build.SUPPORTED_ABIS.firstOrNull() ?: "?"}")
            appendLine(trace)
        }

        // 1) Internal — always present, but requires run-as to read.
        runCatching {
            File(context.filesDir, "crash").apply { mkdirs() }
                .let { File(it, "crash-$stamp.txt") }
                .writeText(body)
        }

        // 2) Public Download — visible in MIUI file manager.
        runCatching {
            writeToPublicDownloads(context, "crash-$stamp.txt", body)
        }.onFailure {
            Log.w(TAG, "Public crash log write skipped: ${it.message}")
        }

        Log.e(TAG, "Wrote crash log to internal files/crash/ and Download/$PUBLIC_SUBDIR/")
    }

    private fun writeToPublicDownloads(context: Context, fileName: String, body: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // API 29+: MediaStore is mandatory for non-app-specific external files.
            val resolver = context.contentResolver
            val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, "text/plain")
                put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/$PUBLIC_SUBDIR")
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val uri: Uri = resolver.insert(collection, values)
                ?: throw IllegalStateException("MediaStore.insert returned null")
            try {
                resolver.openOutputStream(uri)?.use { it.write(body.toByteArray(Charsets.UTF_8)) }
                    ?: throw IllegalStateException("MediaStore openOutputStream returned null")
                values.clear()
                values.put(MediaStore.Downloads.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (t: Throwable) {
                runCatching { resolver.delete(uri, null, null) }
                throw t
            }
        } else {
            // API 28: legacy public Download dir, scoped-storage-free.
            val downloads = Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_DOWNLOADS,
            )
            val target = File(downloads, PUBLIC_SUBDIR).apply { mkdirs() }
            File(target, fileName).writeText(body)
        }
    }
}
