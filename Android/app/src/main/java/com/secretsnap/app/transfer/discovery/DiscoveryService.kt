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

import com.secretsnap.app.transfer.core.PeerDescriptor
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferPlatform

/**
 * Hardware-agnostic discovery abstraction.
 *
 * The UI / service layer must NEVER touch [android.net.nsd.NsdManager],
 * Nearby Connections, or any vendor-specific BLE stack directly. Everything
 * goes through this interface so we can swap implementations per build
 * flavour (FOSS vs Play), per device capability, or per network conditions.
 *
 * ## Implementations
 * - [com.secretsnap.app.transfer.discovery.nearby.NearbyDiscoveryService] —
 *   production Android Play build, uses Google Nearby Connections over WiFi/BT.
 * - [com.secretsnap.app.transfer.discovery.nsd.NsdDiscoveryService] —
 *   FOSS fallback using Android NSD (mDNS). No Google deps.
 * - [com.secretsnap.app.transfer.discovery.ble.BleDiscoveryService] —
 *   Bluetooth Low Energy GATT helper discovery. Used when neither WiFi nor
 *   multicast is available (e.g. MIUI aggressive backgrounding, hotspot-only
 *   environments). Implementation is pluggable via [BleDiscoveryBackend].
 *
 * ## Concurrency
 * Implementations MUST serialise [startDiscovery] / [stopDiscovery] internally.
 * The interface itself is non-suspending for compat with both coroutines and
 * legacy callbacks — long-running operations are offloaded by the
 * implementation.
 */
interface DiscoveryService {

    /** Human-readable identifier of the implementation, used in logs / UI. */
    val transportName: String

    /** True when this backend can actually run on the current device/build. */
    val isAvailable: Boolean

    /**
     * Start advertising this device as a transfer target.
     * Existing listeners are replaced; pass `null` to detach.
     */
    fun startAdvertising(listener: DiscoveryListener?)

    /**
     * Start discovering other devices that are currently advertising.
     */
    fun startDiscovery(listener: DiscoveryListener?)

    /**
     * Open a transport-level connection to [peerId]. The success/failure
     * is reported via [DiscoveryListener.onConnected] / [onDisconnected].
     */
    fun connectToPeer(peerId: String)

    /** Cancel any in-flight discovery, advertisement, or connection. */
    fun stop()
}

/**
 * Stable identity of a peer once a backend has discovered it. Higher layers
 * (e.g. [com.secretsnap.app.transfer.core.TransferRouter]) consume this
 * without knowing whether the underlying transport was WiFi, BLE, or NSD.
 */
data class DiscoveryPeer(
    val id: String,
    val displayName: String,
    val platform: TransferPlatform,
    val supportedModes: Set<TransferMode>,
    val signalStrengthHint: Int? = null,
    val backendId: String,
)

/** Bridge between a [DiscoveryService] and the transport service. */
fun DiscoveryPeer.toDescriptor(): PeerDescriptor = PeerDescriptor(
    id = id,
    displayName = displayName,
    platform = platform,
    supportedModes = supportedModes,
)

interface DiscoveryListener {
    fun onDiscoveryStarted() {}
    fun onDiscoveryFailed(reason: String) {}
    fun onDeviceFound(peer: DiscoveryPeer) {}
    fun onDeviceLost(peerId: String) {}
    fun onConnected(peer: DiscoveryPeer) {}
    fun onDisconnected(reason: String?) {}
}