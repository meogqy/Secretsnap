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

/**
 * Pluggable BLE helper-discovery backend.
 *
 * On Android we cannot speak BLE GATT directly from this module without
 * pulling in the BluetoothLeScanner APIs at compile time — the abstraction
 * lets the Play build inject a real implementation while the FOSS build
 * supplies a no-op. iOS / desktop ports can implement this same interface
 * in Swift or Rust, keeping the discovery state machine identical across
 * platforms.
 *
 * ## Why BLE is needed
 *  - MiUI / EMUI aggressively drop multicast traffic when the app is in
 *    background. A BLE advertisement wake-up signal survives much longer
 *    and can prompt the user to bring the app to foreground.
 *  - When WiFi Direct is unavailable (airplane mode, no router) BLE still
 *    works and can carry a small QR-equivalent payload (16-byte token).
 *  - On iOS, Core Bluetooth is the only way to discover another device
 *    without WiFi, because Multicast Networking requires Local Network
 *    permission since iOS 14.
 */
interface BleDiscoveryBackend {
    /** True when Bluetooth is on AND the OS grants scan/advertise rights. */
    val isReady: Boolean

    /** Begin advertising the [serviceUuid] with [payload]. */
    fun startAdvertising(serviceUuid: String, payload: ByteArray)

    /** Begin scanning for the given [serviceUuid]. */
    fun startScanning(serviceUuid: String)

    fun stop()

    /** Listener; set to null to detach. */
    var listener: BleDiscoveryListener?
}

interface BleDiscoveryListener {
    fun onPeerFound(peerId: String, payload: ByteArray) {}
    fun onPeerLost(peerId: String) {}
    fun onError(reason: String) {}
}