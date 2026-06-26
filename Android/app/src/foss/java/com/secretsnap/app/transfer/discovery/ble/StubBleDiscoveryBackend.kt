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

package com.secretsnap.app.transfer.discovery.ble

import javax.inject.Inject
import javax.inject.Singleton

/**
 * FOSS / no-Google build BLE backend. Real BLE scanning requires the
 * `android.bluetooth.le` APIs at compile time. This stub keeps the
 * abstraction alive so the rest of the discovery layer compiles on
 * FOSS and during unit tests, and so an iOS / desktop port can use the
 * same interface without modification.
 */
@Singleton
class StubBleDiscoveryBackend @Inject constructor() : BleDiscoveryBackend {
    override val isReady: Boolean = false

    override fun startAdvertising(serviceUuid: String, payload: ByteArray) {
        listener?.onError("BLE helper-discovery is disabled in this build")
    }

    override fun startScanning(serviceUuid: String) {
        listener?.onError("BLE helper-discovery is disabled in this build")
    }

    override fun stop() = Unit

    @Volatile
    override var listener: BleDiscoveryListener? = null
}