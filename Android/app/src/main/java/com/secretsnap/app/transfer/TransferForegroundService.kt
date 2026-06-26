/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.Manifest
import android.app.Notification
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.app.ServiceCompat
import com.secretsnap.app.R
import com.secretsnap.app.main.ui.MainActivity
import com.secretsnap.app.notifications.NotificationChannels
import com.secretsnap.app.notifications.createAllNotificationChannels
import com.secretsnap.app.security.permissions.AppPermissions
import com.secretsnap.app.security.permissions.PermissionGuard
import com.secretsnap.app.security.permissions.VendorFlavor
import timber.log.Timber

class TransferForegroundService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_UPDATE -> {
                val message = intent.getStringExtra(EXTRA_MESSAGE)
                    ?: getString(R.string.private_transfer_sending)
                updateNotification(message)
                return START_STICKY
            }
        }

        // Promote to the foreground immediately on entry — Android 12+ enforces a 5-second
        // window (https://developer.android.com/about/versions/12/foreground-services) and
        // MIUI/EMUI can kill the process even sooner if we delay. Keep all prep work
        // synchronous and only invoke startForeground once we have a notification object.
        val message = intent?.getStringExtra(EXTRA_MESSAGE)
            ?: getString(R.string.private_transfer_sending)
        NotificationManagerCompat.from(this).createAllNotificationChannels(this)
        updateNotification(message)
        val foregroundType = resolveForegroundType()
        try {
            ServiceCompat.startForeground(
                this,
                NOTIFICATION_ID,
                buildNotification(message),
                foregroundType,
            )
        } catch (security: SecurityException) {
            // POST_NOTIFICATIONS (API 33+) or background-start denied; bail out gracefully.
            stopSelf()
        } catch (illegal: IllegalArgumentException) {
            stopSelf()
        }
        return START_STICKY
    }

    private fun resolveForegroundType(): Int {
        // FOREGROUND_SERVICE_TYPE_DATA_SYNC was added in API 29. Falls back to the legacy
        // bitmask value 0 on older devices (still required on API 28 / Android 9).
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
        } else {
            0
        }
    }

    private fun updateNotification(content: String) {
        val manager = getSystemService(NOTIFICATION_SERVICE) as android.app.NotificationManager
        manager.notify(NOTIFICATION_ID, buildNotification(content))
    }

    private fun buildNotification(content: String): Notification {
        val launchIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            // PendingIntent.FLAG_IMMUTABLE is required on API 31+ (Android 12).
            // On older devices the flag is silently ignored.
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return NotificationCompat.Builder(this, NotificationChannels.BACKGROUND_TASKS.id)
            .setSmallIcon(R.drawable.ic_database)
            .setContentTitle(getString(R.string.private_transfer_title))
            .setContentText(content)
            .setContentIntent(launchIntent)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .build()
    }

    companion object {
        private const val NOTIFICATION_ID = 1002

        private const val ACTION_STOP = "com.secretsnap.app.transfer.STOP"
        private const val ACTION_UPDATE = "com.secretsnap.app.transfer.UPDATE"
        private const val EXTRA_MESSAGE = "message"

        /**
         * Pre-flight: returns true if the foreground service can be started on
         * this device right now.
         *
         * - API 33+ requires [Manifest.permission.POST_NOTIFICATIONS] to show
         *   the persistent transfer notification. We don't *block* the caller
         *   — the service will still try to start and `onStartCommand` catches
         *   the `SecurityException` from [ServiceCompat.startForeground]. This
         *   helper exists for the UI layer to decide whether to surface a
         *   "notifications are disabled, tap to enable" prompt upfront.
         * - On MIUI/EMUI/ColorOS, the system may delay the permission grant
         *   commit for ~250 ms after the user taps Allow. The caller is
         *   responsible for waiting [VendorFlavor.PERMISSION_CONFIRMATION_DELAY_MS]
         *   before invoking the launcher callback path.
         */
        fun canStartNotifications(context: Context): Boolean {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
            return PermissionGuard.hasPermission(context, AppPermissions.postNotifications)
        }

        fun start(context: Context, message: String? = null) {
            // Defer to canStartNotifications result for caller-side decisions;
            // we still attempt the FGS so existing call sites keep working —
            // onStartCommand will gracefully stopSelf on SecurityException.
            val intent = Intent(context, TransferForegroundService::class.java).apply {
                message?.let { putExtra(EXTRA_MESSAGE, it) }
            }
            runCatching {
                // startForegroundService is required on API 26+ to start a service that
                // will call startForeground within 5 seconds.
                context.startForegroundService(intent)
            }.onFailure { error ->
                // MIUI / EMUI occasionally reject startForegroundService when the
                // process has just been resumed from background. The transfer
                // orchestrator should be notified so it can fall back to QR-only.
                Timber.w(error, "startForegroundService failed; transfer will rely on caller fallback")
            }
        }

        fun updateProgress(context: Context, message: String) {
            val intent = Intent(context, TransferForegroundService::class.java).apply {
                action = ACTION_UPDATE
                putExtra(EXTRA_MESSAGE, message)
            }
            runCatching { context.startService(intent) }
        }

        fun stop(context: Context) {
            val intent = Intent(context, TransferForegroundService::class.java).apply {
                action = ACTION_STOP
            }
            runCatching { context.startService(intent) }
        }
    }
}
