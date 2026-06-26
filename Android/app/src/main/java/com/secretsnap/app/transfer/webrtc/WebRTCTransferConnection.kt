/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.webrtc

import android.content.Context
import com.secretsnap.app.transfer.SignalingManager
import com.secretsnap.app.transfer.protocol.IceCandidateDto
import com.secretsnap.app.transfer.protocol.SignalingBundle
import com.secretsnap.app.transfer.protocol.SnapTransferProtocol
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.withTimeoutOrNull
import org.webrtc.DataChannel
import org.webrtc.IceCandidate
import org.webrtc.MediaConstraints
import org.webrtc.PeerConnection
import org.webrtc.PeerConnectionFactory
import org.webrtc.RtpReceiver
import org.webrtc.SdpObserver
import org.webrtc.SessionDescription
import java.nio.ByteBuffer
import javax.inject.Inject
import javax.inject.Singleton

interface WebRTCTransferListener {
    fun onDataChannelOpen()
    fun onConnectionState(state: PeerConnection.PeerConnectionState)
    fun onFrame(payload: ByteArray)
    fun onError(message: String)
}

@Singleton
class WebRTCTransferConnection @Inject constructor(
    @ApplicationContext private val context: Context,
) {
    private var factory: PeerConnectionFactory? = null
    private var peerConnection: PeerConnection? = null
    private var dataChannel: DataChannel? = null
    private var listener: WebRTCTransferListener? = null
    private val gatheredIce = mutableListOf<IceCandidateDto>()
    private var iceComplete: CompletableDeferred<Unit>? = null

    fun setListener(listener: WebRTCTransferListener?) {
        this.listener = listener
    }

    fun close() {
        dataChannel?.close()
        dataChannel = null
        peerConnection?.close()
        peerConnection = null
        gatheredIce.clear()
    }

    suspend fun createOffer(ephemeralPublicKeyBase64: String): SignalingBundle {
        setupPeerConnection(isOfferer = true)
        val channel = peerConnection?.createDataChannel(
            CHANNEL_LABEL,
            DataChannel.Init().apply {
                ordered = true
            },
        )
        dataChannel = channel
        channel?.registerObserver(dataChannelObserver)

        val offer = createSdp { observer, constraints ->
            peerConnection?.createOffer(observer, constraints)
        }
        setLocalDescription(offer)
        awaitIceGathering()

        return SignalingBundle(
            role = SignalingBundle.ROLE_OFFER,
            sdp = offer.description,
            iceCandidates = SignalingManager.trimIceForQR(gatheredIce.toList()),
            ephemeralPublicKeyBase64 = ephemeralPublicKeyBase64,
        )
    }

    suspend fun createAnswer(
        offer: SignalingBundle,
        ephemeralPublicKeyBase64: String,
    ): SignalingBundle {
        setupPeerConnection(isOfferer = false)
        setRemoteDescription(SessionDescription(SessionDescription.Type.OFFER, offer.sdp))
        addIceCandidates(offer.iceCandidates)

        val answer = createSdp { observer, constraints ->
            peerConnection?.createAnswer(observer, constraints)
        }
        setLocalDescription(answer)
        awaitIceGathering()

        return SignalingBundle(
            role = SignalingBundle.ROLE_ANSWER,
            sdp = answer.description,
            iceCandidates = SignalingManager.trimIceForQR(gatheredIce.toList()),
            ephemeralPublicKeyBase64 = ephemeralPublicKeyBase64,
            sessionId = offer.sessionId,
        )
    }

    suspend fun applyAnswer(answer: SignalingBundle) {
        setRemoteDescription(SessionDescription(SessionDescription.Type.ANSWER, answer.sdp))
        addIceCandidates(answer.iceCandidates)
    }

    fun send(bytes: ByteArray) {
        val buffer = ByteBuffer.wrap(bytes)
        var attempts = 0
        while (attempts < 3_000) {
            if (dataChannel?.send(DataChannel.Buffer(buffer, true)) == true) return
            Thread.sleep(10)
            attempts += 1
        }
    }

    private fun ensureFactory() {
        if (factory != null) return
        synchronized(this) {
            if (factory != null) return
            PeerConnectionFactory.initialize(
                PeerConnectionFactory.InitializationOptions.builder(context.applicationContext)
                    .setEnableInternalTracer(false)
                    .createInitializationOptions(),
            )
            factory = PeerConnectionFactory.builder().createPeerConnectionFactory()
        }
    }

    private fun setupPeerConnection(isOfferer: Boolean) {
        close()
        ensureFactory()
        val rtcConfig = PeerConnection.RTCConfiguration(emptyList()).apply {
            sdpSemantics = PeerConnection.SdpSemantics.UNIFIED_PLAN
            continualGatheringPolicy = PeerConnection.ContinualGatheringPolicy.GATHER_CONTINUALLY
            bundlePolicy = PeerConnection.BundlePolicy.MAXBUNDLE
            rtcpMuxPolicy = PeerConnection.RtcpMuxPolicy.REQUIRE
            tcpCandidatePolicy = PeerConnection.TcpCandidatePolicy.DISABLED
            iceCandidatePoolSize = 0
        }
        peerConnection = factory?.createPeerConnection(rtcConfig, peerObserver)
    }

    private suspend fun createSdp(
        block: (SdpObserver, MediaConstraints) -> Unit,
    ): SessionDescription {
        val deferred = CompletableDeferred<SessionDescription>()
        val constraints = MediaConstraints()
        block(object : SdpObserver {
            override fun onCreateSuccess(description: SessionDescription?) {
                if (description != null) deferred.complete(description)
                else deferred.completeExceptionally(IllegalStateException("Empty SDP"))
            }

            override fun onCreateFailure(error: String?) {
                deferred.completeExceptionally(IllegalStateException(error ?: "SDP failed"))
            }

            override fun onSetSuccess() = Unit
            override fun onSetFailure(error: String?) = Unit
        }, constraints)
        return deferred.await()
    }

    private suspend fun setLocalDescription(description: SessionDescription) {
        val deferred = CompletableDeferred<Unit>()
        peerConnection?.setLocalDescription(object : SdpObserver {
            override fun onSetSuccess() { deferred.complete(Unit) }
            override fun onSetFailure(error: String?) {
                deferred.completeExceptionally(IllegalStateException(error))
            }
            override fun onCreateSuccess(p0: SessionDescription?) = Unit
            override fun onCreateFailure(p0: String?) = Unit
        }, description)
        deferred.await()
    }

    private suspend fun setRemoteDescription(description: SessionDescription) {
        val deferred = CompletableDeferred<Unit>()
        peerConnection?.setRemoteDescription(object : SdpObserver {
            override fun onSetSuccess() { deferred.complete(Unit) }
            override fun onSetFailure(error: String?) {
                deferred.completeExceptionally(IllegalStateException(error))
            }
            override fun onCreateSuccess(p0: SessionDescription?) = Unit
            override fun onCreateFailure(p0: String?) = Unit
        }, description)
        deferred.await()
    }

    private fun addIceCandidates(candidates: List<IceCandidateDto>) {
        candidates.forEach { ice ->
            peerConnection?.addIceCandidate(IceCandidate(ice.sdpMid, ice.sdpMLineIndex, ice.candidate))
        }
    }

    private suspend fun awaitIceGathering() {
        iceComplete = CompletableDeferred()
        // Use withTimeoutOrNull so a slow network does not raise
        // TimeoutCancellationException. Returning null lets the caller
        // emit the offer with whatever candidates we already have — the
        // peer can still complete the connection from a partial bundle,
        // and we never report "coroutine was cancelled" back to the UI.
        try {
            withTimeoutOrNull(ICE_GATHER_TIMEOUT_MS) {
                iceComplete?.await()
            }
        } finally {
            iceComplete = null
        }
    }

    private val peerObserver = object : PeerConnection.Observer {
        override fun onSignalingChange(state: PeerConnection.SignalingState?) = Unit
        override fun onIceConnectionChange(state: PeerConnection.IceConnectionState?) = Unit
        override fun onIceConnectionReceivingChange(receiving: Boolean) = Unit
        override fun onConnectionChange(state: PeerConnection.PeerConnectionState?) {
            state?.let { listener?.onConnectionState(it) }
        }

        override fun onIceGatheringChange(state: PeerConnection.IceGatheringState?) {
            if (state == PeerConnection.IceGatheringState.COMPLETE) {
                iceComplete?.complete(Unit)
            }
        }

        override fun onIceCandidate(candidate: IceCandidate?) {
            candidate ?: return
            gatheredIce.add(
                IceCandidateDto(
                    sdpMid = candidate.sdpMid,
                    sdpMLineIndex = candidate.sdpMLineIndex,
                    candidate = candidate.sdp,
                ),
            )
        }

        override fun onIceCandidatesRemoved(candidates: Array<out IceCandidate>?) = Unit
        override fun onAddStream(stream: org.webrtc.MediaStream?) = Unit
        override fun onRemoveStream(stream: org.webrtc.MediaStream?) = Unit
        override fun onDataChannel(channel: DataChannel?) {
            dataChannel = channel
            channel?.registerObserver(dataChannelObserver)
        }

        override fun onRenegotiationNeeded() = Unit
        override fun onAddTrack(receiver: RtpReceiver?, streams: Array<out org.webrtc.MediaStream>?) = Unit
    }

    private val dataChannelObserver = object : DataChannel.Observer {
        override fun onBufferedAmountChange(previousAmount: Long) = Unit
        override fun onStateChange() {
            if (dataChannel?.state() == DataChannel.State.OPEN) {
                listener?.onDataChannelOpen()
            }
        }

        override fun onMessage(buffer: DataChannel.Buffer?) {
            buffer ?: return
            val bytes = ByteArray(buffer.data.remaining())
            buffer.data.get(bytes)
            listener?.onFrame(bytes)
        }
    }

    companion object {
        private const val CHANNEL_LABEL = "secretsnap-transfer"
        private const val ICE_GATHER_TIMEOUT_MS = 4_000L
    }
}
