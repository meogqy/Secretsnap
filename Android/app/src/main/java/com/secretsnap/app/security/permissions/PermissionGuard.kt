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

package com.secretsnap.app.security.permissions

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import androidx.core.content.PermissionChecker
import timber.log.Timber

/**
 * Centralized permission / capability guard.
 *
 * ## Why this exists
 * - Every entry point that touches a sensitive permission MUST run a
 *   [PermissionChecker] check before calling the underlying API. Skipping the
 *   check on the happy path (because "we just asked") has caused crashes in
 *   the past: MIUI / HarmonyOS sometimes silently revoke a permission after a
 *   background kill, OEM camera apps finish the capture intent with the
 *   permission already gone.
 * - Some vendors (MIUI 13+, EMUI 11+, Magic UI) suppress the rationale dialog
 *   and auto-decline after two requests. We detect the "permanently denied"
 *   state via [shouldOpenSettings] and route the user to system settings
 *   instead of calling the launcher again.
 *
 * ## API level notes
 * - [PermissionChecker.PERMISSION_GRANTED] is preferred over
 *   [PackageManager.PERMISSION_GRANTED]: it also understands the
 *   "permanently denied" state for legacy apps, and gracefully handles
 *   dangerous permissions on older devices.
 * - API 33+ (TIRAMISU) adds `POST_NOTIFICATIONS`, `READ_MEDIA_*`.
 * - API 34+ adds `READ_MEDIA_VISUAL_USER_SELECTED` for partial photo access.
 */
object PermissionGuard {

    /**
     * Synchronous permission probe. Returns true if the user can perform the
     * corresponding action right now.
     *
     * @param context any Context — the method only reads [PackageManager] and
     *                does not retain the reference.
     */
    fun hasPermission(context: Context, permission: String): Boolean {
        if (permission.isBlank()) return false
        return runCatching {
            // PermissionChecker handles all permission protection levels including
            // dangerous ones; result is normalized across API 23–35.
            PermissionChecker.checkSelfPermission(
                context.applicationContext,
                permission,
            ) == PermissionChecker.PERMISSION_GRANTED
        }.onFailure { Timber.w(it, "hasPermission failed for $permission") }
            .getOrDefault(false)
    }

    /**
     * Returns true if at least one of the permissions in [permissions] is granted.
     * Useful for fallback flows (e.g. `READ_MEDIA_IMAGES` on API 33+, falling back
     * to `READ_EXTERNAL_STORAGE` on API 28–32).
     */
    fun hasAny(context: Context, vararg permissions: String): Boolean =
        permissions.any { hasPermission(context, it) }

    /**
     * Returns true if all of the permissions in [permissions] are granted.
     */
    fun hasAll(context: Context, permissions: List<String>): Boolean =
        permissions.all { hasPermission(context, it) }

    /**
     * Whether the user should be sent straight to system settings instead of
     * being shown another permission dialog.
     *
     * Heuristic: on API 30+ we use [shouldShowRequestPermissionRationale] for a
     * definitive answer. On older APIs the rationale is the only signal and is
     * known to be unreliable on MIUI / HarmonyOS — in that case we err on the
     * side of letting the launcher try once more (returning false), and the
     * caller still gets a chance to handle the second decline.
     *
     * @param activityHost an Activity context. Pass a Fragment activity or any
     *                     Context that resolves to one for shouldShowRationale.
     */
    fun shouldOpenSettings(
        activityHost: android.app.Activity,
        permission: String,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return false
        return runCatching {
            // shouldShowRequestPermissionRationale returns false the first time
            // a permission is requested, true on subsequent requests, and false
            // again after the user picks "Don't ask again" / MIUI auto-decline.
            // We want to detect the third case: the launcher will no-op and we
            // need to direct the user to settings.
            !activityHost.shouldShowRequestPermissionRationale(permission)
        }.getOrDefault(false)
    }

    /**
     * Runs [block] only if [permission] is granted. Otherwise invokes [fallback].
     *
     * This is the *single* recommended call site for sensitive capability entry
     * points. The fallback is mandatory — it can render a Toast, navigate to
     * settings, or silently skip — but it must never throw.
     */
    inline fun requirePermissionOr(
        context: Context,
        permission: String,
        block: () -> Unit,
        fallback: () -> Unit,
    ) {
        if (hasPermission(context, permission)) {
            runCatching { block() }
                .onFailure { Timber.e(it, "requirePermissionOr block failed: $permission") }
        } else {
            runCatching { fallback() }
                .onFailure { Timber.e(it, "requirePermissionOr fallback failed: $permission") }
        }
    }
}

/**
 * Vendor-specific tweaks. The [isMiui] / [isHarmonyOs] flags can be read from
 * any thread and are computed once per process via lazy initialisation.
 */
object VendorFlavor {
    private val manufacturer: String by lazy {
        runCatching { Build.MANUFACTURER.lowercase() }.getOrDefault("")
    }
    private val brand: String by lazy {
        runCatching { Build.BRAND.lowercase() }.getOrDefault("")
    }

    val isMiui: Boolean
        get() = manufacturer.contains("xiaomi") ||
            brand.contains("xiaomi") ||
            brand.contains("redmi") ||
            brand.contains("poco")

    val isHarmonyOs: Boolean
        get() = manufacturer.contains("huawei") ||
            brand.contains("huawei") ||
            brand.contains("honor")

    val isOppoFamily: Boolean
        get() = brand.contains("oppo") || brand.contains("realme") || brand.contains("oneplus")

    val isVivoFamily: Boolean
        get() = brand.contains("vivo") || brand.contains("iqoo")

    val isSamsung: Boolean
        get() = manufacturer.contains("samsung") || brand.contains("samsung")

    /**
     * Vendor families that have a known-aggressive background process killer.
     * On those devices, long-running FGS must take extra precautions.
     */
    val requiresAggressiveKeepAlive: Boolean
        get() = isMiui || isOppoFamily || isVivoFamily || isHarmonyOs

    /**
     * Helper: post-start permission check delay used on vendor devices that
     * hold the permission dialog open after the user taps "Allow" and only
     * commit the grant asynchronously (e.g. MIUI 13).
     *
     * The value is in milliseconds. Caller should re-query permission state
     * after this delay if the launcher callback hasn't fired.
     */
    const val PERMISSION_CONFIRMATION_DELAY_MS: Long = 250L
}

/**
 * Convenience: pre-baked permission sets used across the app. Keeping them
 * here means the call sites never have to import [Manifest] directly, which
 * prevents typos in permission names.
 */
object AppPermissions {
    /** API 28–32 / API 33+ unified media access. */
    fun readMediaImages(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_IMAGES
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }

    fun readMediaVideo(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_VIDEO
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }

    fun readMediaAudio(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_AUDIO
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }

    val camera: String get() = Manifest.permission.CAMERA
    val microphone: String get() = Manifest.permission.RECORD_AUDIO
    val postNotifications: String get() = Manifest.permission.POST_NOTIFICATIONS
}
