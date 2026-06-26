/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.strategy

import com.secretsnap.app.transfer.NearbyCallbacks
import com.secretsnap.app.transfer.NearbyTransferConnection
import com.secretsnap.app.transfer.core.NativeTransferTransport
import com.secretsnap.app.transfer.core.PeerDescriptor
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferPlatform
import com.secretsnap.app.transfer.core.TransferRole
import com.secretsnap.app.transfer.core.TransferSessionInfo
import com.secretsnap.app.transfer.core.TransferTransportListener
import com.secretsnap.app.transfer.crypto.TransferSessionCrypto
import com.secretsnap.app.transfer.protocol.NativeHandshake
import com.secretsnap.app.transfer.protocol.SnapTransferProtocol
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class NativeTransferTransportImpl @Inject constructor(
    private val nearby: NearbyTransferConnection,
    private val crypto: TransferSessionCrypto,
) : NativeTransferTransport {

    override val mode: TransferMode = TransferMode.NATIVE
    override var listener: TransferTransportListener? = null
    override val isAvailable: Boolean get() = nearby.isAvailable

    private var sentHandshake = false
    private var didEmitConnect = false
    private var activeEndpointId: String? = null
    private val peerNames = mutableMapOf<String, String>()
    private val peerPubs = mutableMapOf<String, String>()

    override suspend fun start(role: TransferRole) {
        if (!isAvailable) return
        disconnect()
        sentHandshake = false
        didEmitConnect = false
        activeEndpointId = null
        crypto.resetEphemeralKeys()

        val callbacks = NearbyCallbacks(
            onEndpointFound = { endpointId, endpointName ->
                peerNames[endpointId] = endpointName
                listener?.onPeerDiscovered(
                    PeerDescriptor(
                        id = endpointId,
                        displayName = endpointName,
                        platform = TransferPlatform.ANDROID,
                        supportedModes = setOf(TransferMode.NATIVE, TransferMode.WEBRTC),
                    ),
                )
            },
            onConnected = { endpointId ->
                activeEndpointId = endpointId
                sendHandshake()
                val name = peerNames[endpointId] ?: endpointId
                val peerPub = peerPubs[endpointId].orEmpty()
                maybeCompleteConnect(
                    peer = PeerDescriptor(
                        id = endpointId,
                        displayName = name,
                        platform = TransferPlatform.ANDROID,
                        supportedModes = setOf(TransferMode.NATIVE, TransferMode.WEBRTC),
                        ephemeralPublicKeyBase64 = peerPub.ifBlank { null },
                    ),
                    peerPub = peerPub,
                )
            },
            onPayload = { endpointId, bytes -> handlePayload(endpointId, bytes) },
            onError = { listener?.onDisconnected(it) },
        )

        if (role == TransferRole.RECEIVER) {
            nearby.startAdvertising(callbacks)
        } else {
            nearby.startDiscovery(callbacks)
        }
    }

    override fun connectToPeer(peerId: String) {
        val name = peerNames[peerId] ?: peerId
        nearby.connectToEndpoint(peerId, name)
    }

    override fun send(data: ByteArray) {
        nearby.sendPayload(data)
    }

    override fun disconnect() {
        nearby.stop()
        sentHandshake = false
        didEmitConnect = false
        activeEndpointId = null
        peerNames.clear()
        peerPubs.clear()
    }

    private fun sendHandshake() {
        if (sentHandshake) return
        sentHandshake = true
        val handshake = NativeHandshake(ephemeralPub = crypto.ephemeralPublicKeyBase64())
        nearby.sendPayload(handshake.encoded())
    }

    private fun handlePayload(endpointId: String, bytes: ByteArray) {
        NativeHandshake.decodeIfHandshake(bytes)?.let { handshake ->
            peerPubs[endpointId] = handshake.ephemeralPub
            val platform = when (handshake.platform.lowercase()) {
                "ios" -> TransferPlatform.IOS
                "android" -> TransferPlatform.ANDROID
                else -> TransferPlatform.UNKNOWN
            }
            maybeCompleteConnect(
                peer = PeerDescriptor(
                    id = endpointId,
                    displayName = peerNames[endpointId] ?: "SecretSnap",
                    platform = platform,
                    supportedModes = setOf(TransferMode.NATIVE, TransferMode.WEBRTC),
                    ephemeralPublicKeyBase64 = handshake.ephemeralPub,
                ),
                peerPub = handshake.ephemeralPub,
            )
            return
        }
        if (bytes.size >= 4 && String(bytes, 0, 4, Charsets.US_ASCII) == SnapTransferProtocol.MAGIC) {
            listener?.onFrame(bytes)
        }
    }

    private fun maybeCompleteConnect(peer: PeerDescriptor, peerPub: String) {
        if (didEmitConnect || peerPub.isBlank()) return
        didEmitConnect = true
        listener?.onConnected(
            peer,
            TransferSessionInfo(peerEphemeralPublicKeyBase64 = peerPub, mode = TransferMode.NATIVE),
        )
    }
}
