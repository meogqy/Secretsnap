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

package com.secretsnap.app.transfer.discovery

import com.secretsnap.app.transfer.discovery.ble.BleDiscoveryBackend
import com.secretsnap.app.transfer.discovery.ble.BleDiscoveryListener
import javax.inject.Inject
import javax.inject.Singleton
import timber.log.Timber

/**
 * Routing policy for selecting which [DiscoveryService] implementation to
 * run in the current environment.
 *
 * Order of preference:
 *  1. WiFi direct / Nearby when [isAvailable] (Play build, modern device).
 *  2. NSD / mDNS when WiFi is up but Nearby is missing (FOSS, captive
 *     portal, airplane mode + WiFi).
 *  3. BLE helper-discovery when nothing else works.
 *
 * The router never throws — it returns the first backend whose
 * [DiscoveryService.isAvailable] is true. Callers MUST verify
 * [selectedBackend] is non-null before starting a transfer; if it is null
 * the user should be shown the QR-only fallback.
 */
@Singleton
class DiscoveryRouter @Inject constructor(
    private val backends: Set<@JvmSuppressWildcards DiscoveryService>,
    private val bleService: BleDiscoveryBackend,
) {

    data class Decision(
        val backend: DiscoveryService?,
        val bleHelper: BleDiscoveryBackend?,
        val reason: String,
    )

    /**
     * Choose the first backend whose [DiscoveryService.isAvailable] is true.
     * Returns null backend + non-null BLE helper when only BLE is usable.
     */
    fun select(): Decision {
        val sorted = backends.sortedBy { priority(it) }
        for (backend in sorted) {
            if (backend.isAvailable) {
                return Decision(
                    backend = backend,
                    bleHelper = if (bleService.isReady) bleService else null,
                    reason = backend.transportName.lowercase(),
                )
            }
        }
        return if (bleService.isReady) {
            Decision(backend = null, bleHelper = bleService, reason = "ble-only")
        } else {
            Decision(backend = null, bleHelper = null, reason = "no-backend")
        }.also { Timber.i("discovery selected: ${it.reason}") }
    }

    /**
     * Lower = preferred. We prefer Nearby because it is the only backend
     * that does offline peer-to-peer. NSD is the FOSS-friendly fallback.
     */
    private fun priority(backend: DiscoveryService): Int = when {
        backend.transportName.contains("nearby", ignoreCase = true) -> 0
        backend.transportName.contains("nsd", ignoreCase = true) -> 1
        else -> 2
    }
}

/** Convenience extension to keep call-sites short. */
@Suppress("unused")
fun BleDiscoveryBackend.startScanningWith(serviceUuid: String, onPeer: (String, ByteArray) -> Unit) {
    listener = object : BleDiscoveryListener {
        override fun onPeerFound(peerId: String, payload: ByteArray) {
            onPeer(peerId, payload)
        }
    }
    startScanning(serviceUuid)
}