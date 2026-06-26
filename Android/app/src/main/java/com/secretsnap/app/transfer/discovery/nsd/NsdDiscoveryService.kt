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

package com.secretsnap.app.transfer.discovery.nsd

import android.content.Context
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import androidx.core.content.getSystemService
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferPlatform
import com.secretsnap.app.transfer.discovery.DiscoveryListener
import com.secretsnap.app.transfer.discovery.DiscoveryPeer
import com.secretsnap.app.transfer.discovery.DiscoveryService
import com.secretsnap.app.transfer.discovery.NetworkAwarenessCoordinator
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.launch
import timber.log.Timber
import java.nio.charset.StandardCharsets
import java.util.concurrent.ConcurrentHashMap
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Android NSD (Network Service Discovery) backend.
 *
 * NSD wraps mDNS, which is universally supported on Android 8+ without
 * external dependencies. This is the FOSS / Play-fallback discovery
 * channel — it does NOT depend on Google Play Services.
 *
 * ## Limitations vs Nearby
 *  - No offline peer-to-peer (mDNS only works when both peers are on the
 *    same L2 network).
 *  - No end-to-end encryption at the discovery layer (handled by SNAP
 *    session key once the connection is up).
 *  - Some routers drop multicast — mitigated by [NetworkAwarenessCoordinator]
 *    acquiring the WiFi MulticastLock.
 */
@Singleton
class NsdDiscoveryService @Inject constructor(
    @ApplicationContext private val context: Context,
    private val networkCoordinator: NetworkAwarenessCoordinator,
) : DiscoveryService {

    override val transportName: String = "NSD/mDNS"

    override val isAvailable: Boolean
        get() = context.getSystemService<NsdManager>() != null

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val listeners = mutableListOf<DiscoveryListener>()
    private val knownPeers = ConcurrentHashMap<String, DiscoveryPeer>()

    private val serviceType = "_secretsnap._tcp."
    private val serviceName = "SecretSnap-${android.os.Build.MODEL}"

    private var discoveryListener: NsdManager.DiscoveryListener? = null
    private var registrationListener: NsdManager.RegistrationListener? = null

    private val nsdResolveListener = object : NsdManager.ResolveListener {
        override fun onResolveFailed(serviceInfo: NsdServiceInfo, errorCode: Int) {
            Timber.w("NSD resolve failed: $errorCode")
        }

        override fun onServiceResolved(serviceInfo: NsdServiceInfo) {
            val peer = DiscoveryPeer(
                id = serviceInfo.serviceName,
                displayName = serviceInfo.serviceName,
                platform = TransferPlatform.UNKNOWN,
                supportedModes = setOf(TransferMode.NATIVE, TransferMode.WEBRTC),
                backendId = transportName,
            )
            knownPeers[peer.id] = peer
            notify { it.onDeviceFound(peer) }
        }
    }

    override fun startAdvertising(listener: DiscoveryListener?) {
        registerListener(listener)
        val nsd = context.getSystemService<NsdManager>() ?: return
        val info = NsdServiceInfo().apply {
            serviceName = this@NsdDiscoveryService.serviceName
            serviceType = this@NsdDiscoveryService.serviceType
            port = 0 // Filled in by the OS; receiver reads TXT record.
        }
        registrationListener = object : NsdManager.RegistrationListener {
            override fun onServiceRegistered(serviceInfo: NsdServiceInfo) {
                notify { it.onDiscoveryStarted() }
            }

            override fun onRegistrationFailed(serviceInfo: NsdServiceInfo, errorCode: Int) {
                notify { it.onDiscoveryFailed("nsd-registration-$errorCode") }
            }

            override fun onServiceUnregistered(arg0: NsdServiceInfo) = Unit

            override fun onUnregistrationFailed(serviceInfo: NsdServiceInfo, errorCode: Int) = Unit
        }
        runCatching { nsd.registerService(info, NsdManager.PROTOCOL_DNS_SD, registrationListener) }
            .onFailure { Timber.w(it, "registerService failed") }
        networkCoordinator.start()
        scope.launch {
            networkCoordinator.changes.collectLatest { change ->
                if (change == NetworkAwarenessCoordinator.LinkChange.LOST) {
                    notify { it.onDisconnected("network-changed") }
                }
            }
        }
    }

    override fun startDiscovery(listener: DiscoveryListener?) {
        registerListener(listener)
        val nsd = context.getSystemService<NsdManager>() ?: return
        discoveryListener = object : NsdManager.DiscoveryListener {
            override fun onDiscoveryStarted(regType: String) = notify { it.onDiscoveryStarted() }
            override fun onDiscoveryStopped(serviceType: String) = Unit
            override fun onStartDiscoveryFailed(serviceType: String, errorCode: Int) =
                notify { it.onDiscoveryFailed("nsd-discovery-$errorCode") }
            override fun onStopDiscoveryFailed(serviceType: String, errorCode: Int) = Unit

            override fun onServiceFound(service: NsdServiceInfo) {
                runCatching { nsd.resolveService(service, nsdResolveListener) }
                    .onFailure { Timber.w(it, "resolveService failed") }
            }

            override fun onServiceLost(service: NsdServiceInfo) {
                knownPeers.remove(service.serviceName)?.let { notify { l -> l.onDeviceLost(it.id) } }
            }
        }
        runCatching {
            nsd.discoverServices(serviceType, NsdManager.PROTOCOL_DNS_SD, discoveryListener)
        }.onFailure { Timber.w(it, "discoverServices failed") }
        networkCoordinator.start()
    }

    override fun connectToPeer(peerId: String) {
        // NSD itself does not open a socket; the actual transport is owned by
        // the legacy NearbyAdapter. We just notify listeners so they can
        // hand off the peer descriptor to the QR/WebRTC fallback.
        knownPeers[peerId]?.let { notify { l -> l.onConnected(it) } }
    }

    override fun stop() {
        val nsd = context.getSystemService<NsdManager>() ?: return
        runCatching { discoveryListener?.let { nsd.stopServiceDiscovery(it) } }
        runCatching { registrationListener?.let { nsd.unregisterService(it) } }
        discoveryListener = null
        registrationListener = null
        knownPeers.clear()
        networkCoordinator.stop()
        listeners.clear()
    }

    private fun registerListener(listener: DiscoveryListener?) {
        synchronized(listeners) {
            listeners.clear()
            listener?.let { listeners.add(it) }
        }
    }

    private inline fun notify(block: (DiscoveryListener) -> Unit) {
        synchronized(listeners) {
            listeners.toList().forEach { l ->
                runCatching { block(l) }
                    .onFailure { Timber.w(it, "discovery listener threw") }
            }
        }
    }
}