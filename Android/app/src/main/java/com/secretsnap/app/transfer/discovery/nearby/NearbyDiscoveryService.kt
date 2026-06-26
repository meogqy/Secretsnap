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

package com.secretsnap.app.transfer.discovery.nearby

import com.secretsnap.app.transfer.NearbyCallbacks
import com.secretsnap.app.transfer.NearbyTransferConnection
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferPlatform
import com.secretsnap.app.transfer.discovery.DiscoveryListener
import com.secretsnap.app.transfer.discovery.DiscoveryPeer
import com.secretsnap.app.transfer.discovery.DiscoveryService
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Adapter that wraps the legacy [NearbyTransferConnection] so the UI layer
 * can interact with the new [DiscoveryService] abstraction.
 *
 * Both FOSS and Play builds depend on this class — FOSS injects the stub
 * [com.secretsnap.app.transfer.NearbyTransferConnection] whose `isAvailable`
 * is false, causing [isAvailable] to propagate `false` and [DiscoveryRouter]
 * to skip this backend.
 */
@Singleton
class NearbyDiscoveryService @Inject constructor(
    private val nearby: NearbyTransferConnection,
) : DiscoveryService {

    override val transportName: String = "Google Nearby"

    override val isAvailable: Boolean get() = nearby.isAvailable

    @Volatile
    private var listener: DiscoveryListener? = null

    private val bridge = NearbyCallbacks(
        onEndpointFound = { endpointId, endpointName ->
            val peer = DiscoveryPeer(
                id = endpointId,
                displayName = endpointName,
                platform = TransferPlatform.ANDROID,
                supportedModes = setOf(TransferMode.NATIVE, TransferMode.WEBRTC),
                backendId = transportName,
            )
            listener?.onDeviceFound(peer)
        },
        onConnected = { endpointId ->
            // Reuse the cached peer; if discovery never fired, fabricate one.
            val peer = DiscoveryPeer(
                id = endpointId,
                displayName = endpointId,
                platform = TransferPlatform.ANDROID,
                supportedModes = setOf(TransferMode.NATIVE, TransferMode.WEBRTC),
                backendId = transportName,
            )
            listener?.onConnected(peer)
        },
        onPayload = { _, _ -> /* payload delivered via TransferTransport */ },
        onError = { reason -> listener?.onDisconnected(reason) },
    )

    override fun startAdvertising(listener: DiscoveryListener?) {
        this.listener = listener
        if (!isAvailable) {
            listener?.onDiscoveryFailed("nearby-unavailable")
            return
        }
        nearby.startAdvertising(bridge)
    }

    override fun startDiscovery(listener: DiscoveryListener?) {
        this.listener = listener
        if (!isAvailable) {
            listener?.onDiscoveryFailed("nearby-unavailable")
            return
        }
        nearby.startDiscovery(bridge)
    }

    override fun connectToPeer(peerId: String) {
        if (!isAvailable) return
        nearby.connectToEndpoint(peerId, peerId)
    }

    override fun stop() {
        nearby.stop()
        listener = null
    }
}