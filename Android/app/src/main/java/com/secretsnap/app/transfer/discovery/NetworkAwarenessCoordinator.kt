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

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiManager
import androidx.core.content.getSystemService
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.asSharedFlow
import timber.log.Timber
import java.io.IOException
import java.net.InetAddress
import java.net.NetworkInterface
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Tracks network interfaces and notifies listeners when the active link
 * changes — e.g. WiFi → mobile hotspot, captive portal sign-in, or a
 * VPN tunnel re-routes the route.
 *
 * ## Why this is needed
 * The product requirement states that near-field transfers must survive a
 * local IP change. TCP sockets bound to a specific interface become
 * unreachable the moment that interface goes away, and the OS rarely
 * notifies the application before the next send() blocks / throws.
 *
 * ## API level
 * - `ConnectivityManager.NetworkCallback` is API 21+ — fine for minSdk 28.
 * - `WifiManager.MulticastLock` is API 12+ — required to keep mDNS / Nearby
 *   multicast packets alive when the device is in doze (the multicast
 *   buffer drops them otherwise, even when the app is in the foreground
 *   on MIUI 13).
 */
@Singleton
class NetworkAwarenessCoordinator @Inject constructor(
    @ApplicationContext private val context: Context,
) {

    enum class LinkChange { LOST, CHANGED, REGAINED }

    private val _changes = MutableSharedFlow<LinkChange>(extraBufferCapacity = 4)
    val changes: SharedFlow<LinkChange> = _changes.asSharedFlow()

    private var multicastLock: WifiManager.MulticastLock? = null

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            Timber.v("network available: $network")
            _changes.tryEmit(if (lastNetwork == null) LinkChange.REGAINED else LinkChange.CHANGED)
            lastNetwork = network
        }

        override fun onLost(network: Network) {
            Timber.w("network lost: $network")
            _changes.tryEmit(LinkChange.LOST)
            lastNetwork = null
        }

        override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) {
            val wifi = caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
            val cellular = caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)
            Timber.v("network caps wifi=$wifi cellular=$cellular")
            _changes.tryEmit(LinkChange.CHANGED)
        }
    }

    @Volatile private var lastNetwork: Network? = null
    @Volatile private var registered = false

    /**
     * Begin listening for network changes. Idempotent — calling twice is a no-op.
     * Acquires the WiFi multicast lock so mDNS / Nearby advertisements are not
     * dropped by the OS while the app is foregrounded.
     */
    fun start() {
        if (registered) return
        registered = true
        val cm = context.getSystemService<ConnectivityManager>() ?: return
        val request = NetworkRequest.Builder()
            .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .build()
        runCatching { cm.registerNetworkCallback(request, callback) }
            .onFailure { Timber.w(it, "Network callback registration failed") }
        acquireMulticastLock()
    }

    fun stop() {
        if (!registered) return
        registered = false
        val cm = context.getSystemService<ConnectivityManager>()
        runCatching { cm?.unregisterNetworkCallback(callback) }
        releaseMulticastLock()
    }

    /**
     * Acquire the WiFi multicast lock. Multicast packets (mDNS, Nearby
     * advertisement, BLE-assisted discovery) are silently dropped when the
     * device is in doze or when the WiFi stack has gone to low-power mode.
     *
     * The lock is released in [stop] or when the application exits.
     */
    private fun acquireMulticastLock() {
        if (multicastLock?.isHeld == true) return
        runCatching {
            val wifi = context.applicationContext.getSystemService<WifiManager>() ?: return
            multicastLock = wifi.createMulticastLock("secretsnap-discovery")
                .apply {
                    setReferenceCounted(false)
                    acquire()
                }
        }.onFailure { Timber.w(it, "MulticastLock acquire failed") }
    }

    private fun releaseMulticastLock() {
        runCatching {
            multicastLock?.takeIf { it.isHeld }?.release()
        }
        multicastLock = null
    }

    /**
     * Resolve the local IP address on the currently active network.
     *
     * Returns null when:
     *  - No network is connected.
     *  - All candidate interfaces are loopback / down.
     *  - The OS denies access (rare, but seen on hardened MDM profiles).
     *
     * Callers should NOT cache this for longer than a single transfer session
     * because the address can change during a hotspot switch.
     */
    @Suppress("DEPRECATION")
    fun currentLocalIpv4Address(): String? {
        return runCatching {
            val interfaces = NetworkInterface.getNetworkInterfaces() ?: return@runCatching null
            for (iface in interfaces) {
                if (!iface.isUp || iface.isLoopback || iface.isPointToPoint) continue
                val addrs = iface.inetAddresses
                while (addrs.hasMoreElements()) {
                    val addr = addrs.nextElement()
                    if (addr is InetAddress && !addr.isLoopbackAddress &&
                        addr.hostAddress?.contains(':') == false
                    ) {
                        return addr.hostAddress
                    }
                }
            }
            null
        }.onFailure { Timber.w(it, "Interface enumeration failed") }
            .getOrNull()
    }

    /**
     * Build a UDP/TCP socket bound to either the current active network's
     * interface or to `0.0.0.0` (wildcard) when no interface is specified.
     *
     * @param port 0 to let the OS assign an ephemeral port.
     * @param wildcard when true, bind to 0.0.0.0 — required when the
     *                 server might be reached over a tethered network.
     */
    fun bindSocketOrThrow(port: Int, wildcard: Boolean): java.net.ServerSocket {
        return try {
            val addr = if (wildcard) java.net.InetAddress.getByName("0.0.0.0")
            else currentLocalIpv4Address()?.let { java.net.InetAddress.getByName(it) }
                ?: java.net.InetAddress.getByName("0.0.0.0")
            java.net.ServerSocket(port, 50, addr)
        } catch (io: IOException) {
            // Fallback to wildcard on any bind failure — preferred over crashing
            // the transfer, even if it means we accept on every interface.
            Timber.w(io, "Bind failed, falling back to 0.0.0.0")
            java.net.ServerSocket(port)
        }
    }
}