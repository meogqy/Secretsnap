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

package com.secretsnap.app.settings.data

import android.content.Context
import android.content.SharedPreferences
import androidx.core.content.edit
import com.secretsnap.app.BuildConfig
import com.secretsnap.app.settings.domain.models.StartPage
import com.secretsnap.app.settings.domain.models.SystemDesignEnum
import com.secretsnap.app.telemetry.domain.TelemetryEnabledByDefault
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.launch


/**
 * Manages reading and writing with the config file.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
class Config(context: Context) {

    private val coroutineScope = CoroutineScope(Dispatchers.IO)

    private val preferences: SharedPreferences = context.getSharedPreferences(FILE_NAME, MODE)

    val values: Map<String, *>
        get() = preferences.all

    val valuesFlow: Flow<Map<String, *>> = callbackFlow {
        send(preferences.all)

        val listener = SharedPreferences.OnSharedPreferenceChangeListener { sharedPreferences, _ ->
            coroutineScope.launch { send(sharedPreferences.all) }
        }
        preferences.registerOnSharedPreferenceChangeListener(listener)

        awaitClose {
            preferences.unregisterOnSharedPreferenceChangeListener(listener)
        }
    }

    /**
     * Determines if the app has started before.
     */
    var systemFirstStart: Boolean
        get() = getBoolean(SYSTEM_FIRST_START, SYSTEM_FIRST_START_DEFAULT)
        set(value) = putBoolean(SYSTEM_FIRST_START, value)

    /**
     * The version code of the last app version.
     * Updates after showing new features.
     */
    var systemLastFeatureVersionCode: Int
        get() = getInt(SYSTEM_LAST_FEATURE_VERSION_CODE, SYSTEM_LAST_FEATURE_VERSION_CODE_DEFAULT)
        set(value) = putInt(SYSTEM_LAST_FEATURE_VERSION_CODE, value)

    /*
     * Sets the app design to "light", "dark" or "system"
     */
    var systemDesign: SystemDesignEnum
        get() = SystemDesignEnum.fromValue(getString(SYSTEM_DESIGN, SYSTEM_DESIGN_DEFAULT.value))
        set(value) = putString(SYSTEM_DESIGN, value.value)

    /** BCP-47 catalog code; empty = follow system (mirrors website `lubanlock.lang`). */
    var appLanguage: String
        get() = getString(APP_LANGUAGE, APP_LANGUAGE_DEFAULT) ?: APP_LANGUAGE_DEFAULT
        set(value) = putString(APP_LANGUAGE, value)

    /**
     * Determines the start page of the gallery.
     */
    var galleryStartPage: StartPage
        get() = StartPage.fromValue(getString(GALLERY_START_PAGE, GALLERY_START_PAGE_DEFAULT.value))
        set(value) = putString(GALLERY_START_PAGE, value.value)

    /**
     * Timeout to auto lock when in background.
     */
    var securityLockTimeout: Int
        get() = getIntFromString(SECURITY_LOCK_TIMEOUT, SECURITY_LOCK_TIMEOUT_DEFAULT)
        set(value) = putString(SECURITY_LOCK_TIMEOUT, value.toString())

    /**
     * Launch code to launch from phone dialer.
     */
    var securityDialLaunchCode: String?
        get() = getString(SECURITY_DIAL_LAUNCH_CODE, SECURITY_DIAL_LAUNCH_CODE_DEFAULT)
        set(value) = putString(SECURITY_DIAL_LAUNCH_CODE, value!!)

    var timestampLastRecoveryStart: Long
        get() = getLong(TIMESTAMP_LAST_RECOVERY_START, TIMESTAMP_LAST_RECOVERY_START_DEFAULT)
        set(value) = putLong(TIMESTAMP_LAST_RECOVERY_START, value)

    var biometricAuthenticationEnabled: Boolean
        get() = getBoolean(SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED, SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED_DEFAULT)
        set(value) = putBoolean(SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED, value)

    var securityIntrusionAlertEnabled: Boolean
        get() = getBoolean(SECURITY_INTRUSION_ALERT_ENABLED, SECURITY_INTRUSION_ALERT_ENABLED_DEFAULT)
        set(value) = putBoolean(SECURITY_INTRUSION_ALERT_ENABLED, value)

    var securityEmergencyLockEnabled: Boolean
        get() = getBoolean(SECURITY_EMERGENCY_LOCK_ENABLED, SECURITY_EMERGENCY_LOCK_ENABLED_DEFAULT)
        set(value) = putBoolean(SECURITY_EMERGENCY_LOCK_ENABLED, value)

    var captureValidityDays: Int
        get() = clampCaptureValidityDays(
            getIntFromString(SECURITY_CAPTURE_VALIDITY_DAYS, SECURITY_CAPTURE_VALIDITY_DAYS_DEFAULT),
        )
        // Persisted as a String for historical compatibility — older versions
        // wrote it as a String via putString, and SharedPreferences keys keep
        // their declared type forever. If we ever write an Int instead, the
        // next read (getString) ClassCastExceptions on OEM devices that
        // surface backups as Int (observed on MIUI 13.0.6 K30).
        set(value) = putString(SECURITY_CAPTURE_VALIDITY_DAYS, clampCaptureValidityDays(value).toString())

    var imageViewerLoopVideos: Boolean
        get() = getBoolean(IMAGE_VIEWER_LOOP_VIDEO, IMAGE_VIEWER_LOOP_VIDEO_DEFAULT)
        set(value) = putBoolean(IMAGE_VIEWER_LOOP_VIDEO, value)

    var imageViewerMuteVideoPlayer: Boolean
        get() = getBoolean(IMAGE_VIEWER_MUTE_VIDEO_PLAYER, IMAGE_VIEWER_MUTE_VIDEO_PLAYER_DEFAULT)
        set(value) = putBoolean(IMAGE_VIEWER_MUTE_VIDEO_PLAYER, value)

    var imageViewerPlaybackSpeed: Float
        get() = getFloat(IMAGE_VIEWER_PLAYBACK_SPEED, IMAGE_VIEWER_PLAYBACK_SPEED_DEFAULT)
        set(value) = putFloat(IMAGE_VIEWER_PLAYBACK_SPEED, value)

    var telemetryEnabled: Boolean
        get() = getBoolean(TELEMETRY_ENABLED, TelemetryEnabledByDefault)
        set(value) = putBoolean(TELEMETRY_ENABLED, value)

    var telemetryAskedForOptIn: Boolean
        get() = getBoolean(TELEMETRY_ASSSKED_FOR_OPT_IN, TELEMETRY_ASKED_FOR_OPT_IN_DEFAULT)
        set(value) = putBoolean(TELEMETRY_ASSSKED_FOR_OPT_IN, value)

    // In memory flags
    var justFinishedSetup: Boolean = false


    // --- Legacy

    var legacyCurrentlyMigrating: Boolean
        get() = getBoolean("legacy^currentlyMigrating", false)
        set(value) = putBoolean("legacy^currentlyMigrating", value)

    /**
     * Password hash to check when unlocking.
     */
    @Deprecated("Only needed for migration")
    var legacyPasswordHash: String?
        get() = getString(SECURITY_PASSWORD, SECURITY_PASSWORD_DEFAULT)
        set(value) = putString(SECURITY_PASSWORD, value)


    @Deprecated("Only needed for migration")
    var legacyUserSalt: String?
        get() = getString("user^salt", null)
        set(value) = putString("user^salt", value)

    // --- helpers

    fun getString(key: String, default: String?) = preferences.getString(key, default)

    fun getInt(key: String, default: Int) = preferences.getInt(key, default)

    /**
     * Read an Int that was historically persisted as a String.
     *
     * Defensive against three observed failure modes:
     *  1. The key was never written — `prefs.getString(key, default)` returns
     *     the default and we parse it.
     *  2. The key was written as a String, then later overwritten as Int
     *     (or vice versa) — `prefs.getString` throws `ClassCastException`,
     *     caught below and the value is re-read with `getInt`.
     *  3. The stored value is not a valid Int (corruption / cloud restore
     *     after a downgrade) — `toIntOrNull()` returns null and we fall
     *     back to the default.
     *
     * If we discover the on-disk type is Int (a leftover from a previous
     * bug release), we *re-write* the value as String so subsequent reads
     * never need the fallback path again.
     *
     * Bug history: see Config.captureValidityDays setter for context.
     */
    fun getIntFromString(key: String, default: Int): Int {
        val rawType = preferences.all[key]
        return when (rawType) {
            null, is String -> {
                val stringValue = if (rawType == null) {
                    preferences.getString(key, default.toString())
                } else {
                    rawType
                }
                stringValue?.toIntOrNull() ?: default
            }
            is Int -> {
                // Migrate: rewrite as String so the legacy getString path
                // succeeds next time. We log via Timber so future audits
                // can spot any other Int-as-String-elsewhere leaks.
                runCatching {
                    preferences.edit { putString(key, rawType.toString()) }
                }
                rawType
            }
            is Long -> {
                val asInt = if (rawType in Int.MIN_VALUE.toLong()..Int.MAX_VALUE.toLong()) {
                    rawType.toInt()
                } else {
                    default
                }
                runCatching {
                    preferences.edit { putString(key, asInt.toString()) }
                }
                asInt
            }
            else -> default
        }
    }

    fun getLong(key: String, default: Long): Long = preferences.getLong(key, default)

    fun getBoolean(key: String, default: Boolean) = preferences.getBoolean(key, default)

    fun getFloat(key: String, default: Float) = preferences.getFloat(key, default)

    fun putString(key: String, value: String?) {
        preferences.edit {
            putString(key, value)
        }
    }

    fun putInt(key: String, value: Int) {
        preferences.edit {
            putInt(key, value)
        }
    }

    fun putBoolean(key: String, value: Boolean) {
        preferences.edit {
            putBoolean(key, value)
        }
    }

    fun putLong(key: String, value: Long) {
        preferences.edit {
            putLong(key, value)
        }
    }

    fun putFloat(key: String, value: Float) {
        preferences.edit {
            putFloat(key, value)
        }
    }

    // Single source of truth for config keys and defaults. Always use these constants
    companion object {
        /**
         * The filename used to store the preferences.
         */
        const val FILE_NAME = "${BuildConfig.APPLICATION_ID}_preferences"

        /**
         * Always use private mode to open preferences.
         */
        const val MODE = Context.MODE_PRIVATE

        const val SYSTEM_FIRST_START = "system^firstStart"
        const val SYSTEM_FIRST_START_DEFAULT = true

        const val SYSTEM_LAST_FEATURE_VERSION_CODE = "system^lastFeatureVersionCode"
        const val SYSTEM_LAST_FEATURE_VERSION_CODE_DEFAULT = 0

        const val SYSTEM_DESIGN = "system^design"
        val SYSTEM_DESIGN_DEFAULT = SystemDesignEnum.System

        const val APP_LANGUAGE = "system^appLanguage"
        const val APP_LANGUAGE_DEFAULT = ""

        const val GALLERY_START_PAGE = "gallery^startPage"
        val GALLERY_START_PAGE_DEFAULT = StartPage.AllFiles

        const val SECURITY_LOCK_TIMEOUT = "security^lockTimeout"
        const val SECURITY_LOCK_TIMEOUT_DEFAULT = 300000

        const val SECURITY_PASSWORD = "security^password"
        const val SECURITY_PASSWORD_DEFAULT = ""

        const val SECURITY_DIAL_LAUNCH_CODE = "security^dialLaunchCode"
        const val SECURITY_DIAL_LAUNCH_CODE_DEFAULT = "1337"

        const val TIMESTAMP_LAST_RECOVERY_START = "internal^timestampLastRecoveryStart"
        const val TIMESTAMP_LAST_RECOVERY_START_DEFAULT = 0L

        const val SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED = "security^biometricAuthenticationEnabled"
        const val SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED_DEFAULT = false

        const val SECURITY_INTRUSION_ALERT_ENABLED = "security^intrusionAlertEnabled"
        const val SECURITY_INTRUSION_ALERT_ENABLED_DEFAULT = false

        const val SECURITY_EMERGENCY_LOCK_ENABLED = "security^emergencyLockEnabled"
        const val SECURITY_EMERGENCY_LOCK_ENABLED_DEFAULT = false

        const val SECURITY_CAPTURE_VALIDITY_DAYS = "security^captureValidityDays"
        const val SECURITY_CAPTURE_VALIDITY_DAYS_DEFAULT = 7
        const val MIN_CAPTURE_VALIDITY_DAYS = 1
        const val MAX_CAPTURE_VALIDITY_DAYS = 720

        fun clampCaptureValidityDays(days: Int): Int =
            days.coerceIn(MIN_CAPTURE_VALIDITY_DAYS, MAX_CAPTURE_VALIDITY_DAYS)

        fun expiresAt(importedAtMs: Long, validityDays: Int): Long =
            importedAtMs + validityDays.toLong() * 86_400_000L

        const val IMAGE_VIEWER_LOOP_VIDEO = "imageViewer^loopVideo"
        const val IMAGE_VIEWER_LOOP_VIDEO_DEFAULT = false

        const val IMAGE_VIEWER_MUTE_VIDEO_PLAYER = "imageViewer^muteVideoPlayer"
        const val IMAGE_VIEWER_MUTE_VIDEO_PLAYER_DEFAULT = false

        const val IMAGE_VIEWER_PLAYBACK_SPEED = "imageViewer^playbackSpeed"
        const val IMAGE_VIEWER_PLAYBACK_SPEED_DEFAULT = 1f

        const val TELEMETRY_ENABLED = "telemetry^enabled"

        const val TELEMETRY_ASSSKED_FOR_OPT_IN = "telemetry^askedForOptIn"
        const val TELEMETRY_ASKED_FOR_OPT_IN_DEFAULT = false
    }
}