/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.strategy

import com.secretsnap.app.transfer.core.PeerDescriptor
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferRole
import com.secretsnap.app.transfer.core.TransferSessionInfo
import com.secretsnap.app.transfer.core.TransferTransport
import com.secretsnap.app.transfer.core.TransferTransportListener
import com.secretsnap.app.transfer.webrtc.WebRTCTransferConnection
import com.secretsnap.app.transfer.webrtc.WebRTCTransferListener
import org.webrtc.PeerConnection
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class WebRtcTransferTransport @Inject constructor(
    private val connection: WebRTCTransferConnection,
) : TransferTransport {

    override val mode: TransferMode = TransferMode.WEBRTC
    override var listener: TransferTransportListener? = null

    private val webrtcListener = object : WebRTCTransferListener {
        override fun onDataChannelOpen() {
            listener?.onConnected(
                PeerDescriptor(
                    id = "webrtc-peer",
                    displayName = "SecretSnap",
                    platform = com.secretsnap.app.transfer.core.TransferPlatform.UNKNOWN,
                    supportedModes = setOf(TransferMode.WEBRTC),
                ),
                TransferSessionInfo(peerEphemeralPublicKeyBase64 = "", mode = TransferMode.WEBRTC),
            )
        }

        override fun onConnectionState(state: PeerConnection.PeerConnectionState) {
            if (state == PeerConnection.PeerConnectionState.FAILED ||
                state == PeerConnection.PeerConnectionState.DISCONNECTED
            ) {
                listener?.onDisconnected("Connection failed")
            }
        }

        override fun onFrame(payload: ByteArray) {
            listener?.onFrame(payload)
        }

        override fun onError(message: String) {
            listener?.onDisconnected(message)
        }
    }

    init {
        connection.setListener(webrtcListener)
    }

    override suspend fun start(role: TransferRole) {
        // WebRTC is established via QR signaling.
    }

    override fun send(data: ByteArray) {
        connection.send(data)
    }

    override fun disconnect() {
        connection.close()
    }

    fun connection(): WebRTCTransferConnection = connection
}
