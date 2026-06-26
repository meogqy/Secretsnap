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

package com.secretsnap.app

import android.app.Application
import android.content.Context
import android.content.Intent
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import androidx.lifecycle.ProcessLifecycleOwner
import dagger.hilt.android.HiltAndroidApp
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.main.ui.MainActivity
import com.secretsnap.app.model.repositories.CleanupDeadFilesUseCase
import com.secretsnap.app.localization.AppLocaleManager
import com.secretsnap.app.diagnostics.LocalCrashReporter
import com.secretsnap.app.other.setAppDesign
import com.secretsnap.app.security.ContentExpirationService
import com.secretsnap.app.security.EmergencyLockMonitor
import com.secretsnap.app.security.IntrusionAlertService
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.telemetry.domain.TelemetryService
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import timber.log.Timber
import javax.inject.Inject

/**
 * Base Application class.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
@HiltAndroidApp
class BaseApplication : Application(), DefaultLifecycleObserver {

    @Inject
    lateinit var appScope: CoroutineScope

    @Inject
    lateinit var config: Config

    @Inject
    lateinit var sessionRepository: SessionRepository

    @Inject
    lateinit var cleanupDeadFilesUseCase: CleanupDeadFilesUseCase

    @Inject
    lateinit var telemetryService: TelemetryService

    @Inject
    lateinit var emergencyLockMonitor: EmergencyLockMonitor

    @Inject
    lateinit var intrusionAlertService: IntrusionAlertService

    @Inject
    lateinit var contentExpirationService: ContentExpirationService


    private var wentToBackgroundAt = 0L
    private var ignoreNextTimeout = false

    override fun attachBaseContext(base: Context) {
        // Must use `base` — applicationContext is null until after super.attachBaseContext().
        AppLocaleManager.applyStoredLocale(base, Config(base))
        super.attachBaseContext(base)
    }

    override fun onCreate() {
        super<Application>.onCreate()
        ProcessLifecycleOwner.get().lifecycle.addObserver(this)
        telemetryService.setup()

        if (BuildConfig.DEBUG || shouldEnableVerboseLogging()) {
            Timber.plant(Timber.DebugTree())
            LocalCrashReporter.install(this)
        }

        AppLocaleManager.applyStoredLocale(this, config)
        setAppDesign(config.systemDesign)
        cleanupDeadFilesUseCase()
        intrusionAlertService.performLaunchMaintenance()
        purgeExpiredContent()
    }

    private fun purgeExpiredContent() {
        appScope.launch {
            if (isVaultUnlocked()) {
                contentExpirationService.purgeExpired()
            }
        }
    }

    override fun onDestroy(owner: LifecycleOwner) {
        super.onDestroy(owner)
        appScope.cancel()
        ProcessLifecycleOwner.get().lifecycle.removeObserver(this)
    }

    override fun onStart(owner: LifecycleOwner) {
        super.onStart(owner)

        // synchronized read-modify-write to avoid races with
        // markExternalCapturePending() being called from a Fragment callback.
        val shouldLock = synchronized(this) {
            val skip = ignoreNextTimeout
            if (skip) {
                ignoreNextTimeout = false
            }
            !skip &&
                config.securityLockTimeout != -1 &&
                wentToBackgroundAt != 0L &&
                System.currentTimeMillis() - wentToBackgroundAt >= config.securityLockTimeout
        }

        if (shouldLock) {
            try {
                lockApp()
            } catch (t: Throwable) {
                // Defensive: vault lock failure must not crash the activity-resume path.
                Timber.e(t, "lockApp failed during onStart")
            }
        }

        if (isVaultUnlocked()) {
            emergencyLockMonitor.start { lockApp() }
            purgeExpiredContent()
        }
    }

    override fun onStop(owner: LifecycleOwner) {
        super.onStop(owner)

        emergencyLockMonitor.stop()
        wentToBackgroundAt = System.currentTimeMillis()
    }

    private fun isVaultUnlocked(): Boolean =
        runCatching { sessionRepository.require(); true }.getOrDefault(false)

    /**
     * Ignore next check for lock timeout.
     */
    fun ignoreNextTimeout() {
        ignoreNextTimeout = true
    }

    /**
     * MIUI and other OEMs may keep the user in the system camera for a long time.
     * Reset the background timer so returning from capture does not immediately lock the vault.
     *
     * Safe to call from any thread, from any process state — including when the
     * Fragment that triggered the capture has already been destroyed by MIUI's
     * aggressive back-stack recycling.
     */
    fun markExternalCapturePending() {
        // Synchronized so the read-modify-write cannot race with onStop().
        synchronized(this) {
            ignoreNextTimeout = true
            wentToBackgroundAt = 0L
        }
    }

    /**
     * Reset the [EncryptionManager], set [applicationState] to [ApplicationState.LOCKED] and start [MainActivity] with NEW_TESK.
     */
    fun lockApp() {
        sessionRepository.reset()

        val intent = Intent(this, MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        startActivity(intent)
    }

    private fun shouldEnableVerboseLogging(): Boolean {
        val raw = System.getenv("SECRETSNAP_LOG_LEVEL") ?: BuildConfig.LOG_LEVEL
        return raw.equals("debug", ignoreCase = true) || raw.equals("info", ignoreCase = true)
    }
}