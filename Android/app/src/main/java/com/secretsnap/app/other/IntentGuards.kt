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

package com.secretsnap.app.other

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.app.ActivityOptionsCompat
import androidx.activity.result.ActivityResultLauncher

/**
 * Helpers for launching external Activities (system camera, file pickers, scanner)
 * in a way that survives vendor-specific quirks.
 */
object IntentGuards {

    /**
     * Returns true when at least one activity can handle [intent].
     * Use before launching ACTION_IMAGE_CAPTURE / ACTION_VIDEO_CAPTURE to avoid
     * ActivityNotFoundException on devices without a camera app (some emulators, MDM-locked phones).
     *
     * The [context] is used only for [PackageManager] lookup — `applicationContext`
     * is safe to pass. The result is computed synchronously and not retained.
     */
    fun isResolvable(context: Context, intent: Intent): Boolean {
        // applicationContext 防止调用方误传 Activity 时被长生命周期对象捕获导致泄露
        val pm = context.applicationContext.packageManager
        val resolved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(
                intent,
                PackageManager.ResolveInfoFlags.of(0L),
            )
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }
        return resolved.isNotEmpty()
    }

    /**
     * Wraps an ActivityResultLauncher launch with two safety nets:
     *  1) verifies the intent is resolvable, otherwise reports [onMissing] and skips launch
     *  2) catches ActivityNotFoundException, SendIntentException, SecurityException
     *     that some OEM camera apps (e.g. MIUI) throw under specific configurations
     */
    inline fun <I> ActivityResultLauncher<I>.launchSafe(
        context: Context,
        intent: Intent,
        onMissing: () -> Unit,
        options: ActivityResultCompatOptions? = null,
    ) {
        if (!isResolvable(context, intent)) {
            onMissing()
            return
        }
        try {
            val compat = options?.toOptions()
            launch(intent as I, compat as ActivityOptionsCompat?)
        } catch (notFound: android.content.ActivityNotFoundException) {
            onMissing()
        } catch (security: SecurityException) {
            // Some OEM camera apps (MIUI etc.) require extra grants on first run.
            onMissing()
        }
    }

    /**
     * Build a "go to app settings" intent.
     */
    fun appSettingsIntent(context: Context, packageName: String = context.packageName): Intent {
        return Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", packageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
    }

    fun shouldShowRationale(activity: Activity, permission: String): Boolean =
        ActivityCompat.shouldShowRequestPermissionRationale(activity, permission)
}

class ActivityResultCompatOptions(
    private val options: ActivityOptionsCompat? = null,
) {
    fun toOptions(): ActivityOptionsCompat? = options
}
