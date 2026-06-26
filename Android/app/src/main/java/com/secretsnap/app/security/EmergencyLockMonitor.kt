/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.security

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import com.secretsnap.app.settings.data.Config
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Locks the app when the device is placed face-down and held flat briefly (iOS parity).
 */
@Singleton
class EmergencyLockMonitor @Inject constructor(
    @ApplicationContext context: Context,
    private val config: Config,
) : SensorEventListener {

    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val gravitySensor = sensorManager.getDefaultSensor(Sensor.TYPE_GRAVITY)
        ?: sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

    private var onLock: (() -> Unit)? = null
    private var isLockedForCurrentFlip = false
    private var faceDownCandidateSince: Long? = null

    fun start(onLock: () -> Unit) {
        if (!config.securityEmergencyLockEnabled) return
        stop()
        this.onLock = onLock
        gravitySensor?.let {
            sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
    }

    fun stop() {
        sensorManager.unregisterListener(this)
        onLock = null
        isLockedForCurrentFlip = false
        faceDownCandidateSince = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (!config.securityEmergencyLockEnabled) return
        val z = event.values[2]
        val x = event.values[0]
        val y = event.values[1]

        val isFlatFaceDown = z > 0.94f && kotlin.math.abs(x) < 0.18f && kotlin.math.abs(y) < 0.18f

        if (isFlatFaceDown) {
            if (faceDownCandidateSince == null) {
                faceDownCandidateSince = System.currentTimeMillis()
            } else if (!isLockedForCurrentFlip) {
                val since = faceDownCandidateSince!!
                if (System.currentTimeMillis() - since >= 350L) {
                    isLockedForCurrentFlip = true
                    onLock?.invoke()
                }
            }
        } else {
            faceDownCandidateSince = null
            if (z < 0.55f) {
                isLockedForCurrentFlip = false
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}
