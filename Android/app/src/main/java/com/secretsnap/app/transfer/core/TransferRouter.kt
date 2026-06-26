/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.core

class TransferRouter(
    private val nativeAvailable: Boolean,
    private val localPlatform: TransferPlatform,
) {
    sealed class RouteDecision {
        data class UseNative(val peer: PeerDescriptor) : RouteDecision()
        data class UseWebRTC(val reason: WebRTCFallbackReason) : RouteDecision()
        data object KeepDiscovering : RouteDecision()
    }

    enum class WebRTCFallbackReason { CROSS_PLATFORM, NATIVE_TIMEOUT, NATIVE_UNAVAILABLE }

    val nativeDiscoveryTimeoutMs: Long = 8_000

    fun routeForSender(
        discoveredPeers: List<PeerDescriptor>,
        selectedPeerId: String? = null,
    ): RouteDecision {
        if (selectedPeerId != null) {
            val peer = discoveredPeers.firstOrNull { it.id == selectedPeerId } ?: return RouteDecision.KeepDiscovering
            return routeTo(peer)
        }

        val nativeCandidates = discoveredPeers.filter {
            it.platform == localPlatform && TransferMode.NATIVE in it.supportedModes
        }
        if (nativeCandidates.size == 1) return RouteDecision.UseNative(nativeCandidates.first())
        if (discoveredPeers.any { it.platform != localPlatform && it.platform != TransferPlatform.UNKNOWN }) {
            return RouteDecision.UseWebRTC(WebRTCFallbackReason.CROSS_PLATFORM)
        }
        if (nativeCandidates.size > 1) return RouteDecision.KeepDiscovering
        return RouteDecision.KeepDiscovering
    }

    fun routeTo(peer: PeerDescriptor): RouteDecision {
        if (peer.platform == localPlatform &&
            TransferMode.NATIVE in peer.supportedModes &&
            nativeAvailable
        ) {
            return RouteDecision.UseNative(peer)
        }
        return RouteDecision.UseWebRTC(WebRTCFallbackReason.CROSS_PLATFORM)
    }

    fun routeOnDiscoveryTimeout(): RouteDecision =
        if (nativeAvailable) {
            RouteDecision.UseWebRTC(WebRTCFallbackReason.NATIVE_TIMEOUT)
        } else {
            RouteDecision.UseWebRTC(WebRTCFallbackReason.NATIVE_UNAVAILABLE)
        }
}
