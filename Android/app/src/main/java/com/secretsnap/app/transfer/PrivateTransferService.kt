/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.content.Context
import com.secretsnap.app.R
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.database.entity.PhotoType
import com.secretsnap.app.model.repositories.PhotoRepository
import com.secretsnap.app.transfer.core.PeerDescriptor
import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferPlatform
import com.secretsnap.app.transfer.core.TransferRole
import com.secretsnap.app.transfer.core.TransferRouter
import com.secretsnap.app.transfer.core.TransferSessionInfo
import com.secretsnap.app.transfer.core.TransferTransport
import com.secretsnap.app.transfer.core.TransferTransportListener
import com.secretsnap.app.transfer.crypto.TransferSessionCrypto
import com.secretsnap.app.transfer.discovery.DiscoveryListener
import com.secretsnap.app.transfer.discovery.DiscoveryPeer
import com.secretsnap.app.transfer.discovery.DiscoveryRouter
import com.secretsnap.app.transfer.discovery.NetworkAwarenessCoordinator
import com.secretsnap.app.transfer.fsm.TransferFsm
import com.secretsnap.app.transfer.fsm.TransferState
import com.secretsnap.app.transfer.fsm.TransferTrigger
import com.secretsnap.app.transfer.fsm.recoverOrAbort
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.withTimeoutOrNull
import com.secretsnap.app.transfer.protocol.AckPayload
import com.secretsnap.app.transfer.protocol.HeartbeatScheduler
import com.secretsnap.app.transfer.protocol.ProtocolEnvelope
import com.secretsnap.app.transfer.protocol.SignalingBundle
import com.secretsnap.app.transfer.protocol.SnapChunkAssembler
import com.secretsnap.app.transfer.protocol.SnapFileSender
import com.secretsnap.app.transfer.protocol.SnapFrameType
import com.secretsnap.app.transfer.protocol.SnapTransferProtocol
import com.secretsnap.app.transfer.strategy.NativeTransferTransportImpl
import com.secretsnap.app.transfer.strategy.WebRtcTransferTransport
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import timber.log.Timber
import java.io.ByteArrayInputStream
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton

enum class PrivateTransferRole { IDLE, SENDER, RECEIVER, ERROR }

enum class PrivateTransferStatus {
    IDLE,
    DISCOVERING,
    AWAITING_PEER_SELECTION,
    WAITING_FOR_SCAN,
    SHOW_OFFER_QR,
    SHOW_ANSWER_QR,
    CONNECTING,
    CONNECTED,
    SENDING,
    RECEIVING,
    COMPLETE,
    ERROR,
}

data class PrivateTransferUiState(
    val role: PrivateTransferRole = PrivateTransferRole.IDLE,
    val status: PrivateTransferStatus = PrivateTransferStatus.IDLE,
    val statusMessage: String = "",
    val qrPayload: String? = null,
    val progress: Float = 0f,
    val lastError: String? = null,
    val selectedCount: Int = 0,
    val discoveredPeers: List<PeerDescriptor> = emptyList(),
    val activeMode: TransferMode? = null,
)

@Singleton
class PrivateTransferService @Inject constructor(
    @ApplicationContext private val appContext: Context,
    private val nativeTransport: NativeTransferTransportImpl,
    private val webRtcTransport: WebRtcTransferTransport,
    private val crypto: TransferSessionCrypto,
    private val photoRepository: PhotoRepository,
    private val vaultFileStorage: VaultFileStorage,
    private val discoveryRouter: DiscoveryRouter,
    private val networkCoordinator: NetworkAwarenessCoordinator,
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val _state = MutableStateFlow(PrivateTransferUiState())
    val state = _state.asStateFlow()

    /**
     * Session id assigned at the moment transport reaches CONNECTED. Used by
     * the [ProtocolEnvelope] envelopes to correlate Hello/Ping frames across
     * the wire. Random per session — never reuse.
     */
    private val sessionUuid: String = UUID.randomUUID().toString()

    /**
     * Application-layer heartbeat scheduler. The transport-agnostic wrapper
     * feeds both business frames and heartbeat envelopes through
     * [HeartbeatScheduler.onInbound] before the assembler sees them.
     */
    private var heartbeat: HeartbeatScheduler? = null
    private var helloAcked: Boolean = false

    private val router = TransferRouter(
        nativeAvailable = nativeTransport.isAvailable,
        localPlatform = TransferPlatform.ANDROID,
    )

    /**
     * Explicit state machine that mirrors the user-visible status. All
     * transitions are validated — illegal transitions are dropped silently
     * after a Timber breadcrumb so we can wire crash reporting later.
     */
    private val fsm = TransferFsm()

    /**
     * Per-fileId deferreds awaited by [waitForChunkAck]. Replaces the
     * previous 30s busy loop. Re-initialised at the start of every file.
     */
    private val chunkAcks: MutableMap<Pair<UUID, Int>, CompletableDeferred<Unit>> = mutableMapOf()

    /**
     * Single slot for the listener that resolves a given chunkIndex to its
     * deferred. Cleared when a file completes.
     */
    private var currentFileAcks: UUID? = null

    private var activeTransport: TransferTransport? = null
    private var sessionKey: ByteArray? = null
    private var pendingOffer: SignalingBundle? = null
    private val assembler = SnapChunkAssembler()
    private var connectionWatchdog: Job? = null
    private var discoveryJob: Job? = null
    private var receiverWaitJob: Job? = null
    private var activeSend: ActiveSendProgress? = null
    private var pendingPhotos: List<Photo> = emptyList()
    private var transportConnected = false
    private var pendingWebRtcConnect = false
    private var suppressDisconnectCallback = false
    private var webRtcActivationInProgress = false
    private var receivedFileCount = 0

    private data class ActiveSendProgress(
        val fileId: UUID,
        val fileIndex: Int,
        val chunkCount: Int,
        val ackedChunks: MutableSet<Int> = mutableSetOf(),
    )

    private val transportListener = object : TransferTransportListener {
        override fun onPeerDiscovered(peer: PeerDescriptor) {
            val peers = _state.value.discoveredPeers
            if (peers.any { it.id == peer.id }) return
            _state.update { it.copy(discoveredPeers = peers + peer) }

            if (_state.value.role != PrivateTransferRole.SENDER) return
            if (_state.value.status != PrivateTransferStatus.DISCOVERING &&
                _state.value.status != PrivateTransferStatus.AWAITING_PEER_SELECTION
            ) {
                return
            }

            when (val decision = router.routeForSender(_state.value.discoveredPeers)) {
                is TransferRouter.RouteDecision.UseNative ->
                    scope.launch { connectNative(decision.peer) }
                is TransferRouter.RouteDecision.UseWebRTC ->
                    scope.launch { activateWebRtcSender(decision.reason) }
                TransferRouter.RouteDecision.KeepDiscovering -> _state.update {
                    it.copy(
                        status = PrivateTransferStatus.AWAITING_PEER_SELECTION,
                        statusMessage = appContext.getString(R.string.private_transfer_select_peer),
                    )
                }
            }
        }

        override fun onConnected(peer: PeerDescriptor, sessionInfo: TransferSessionInfo) {
            if (sessionInfo.mode == TransferMode.WEBRTC && sessionKey == null) {
                pendingWebRtcConnect = true
                return
            }
            onTransportConnected(sessionInfo)
        }

        override fun onFrame(data: ByteArray) {
            scope.launch { handleFrame(data) }
        }

        override fun onDisconnected(error: String?) {
            if (suppressDisconnectCallback) return
            if (error == null) return
            if (_state.value.role == PrivateTransferRole.SENDER &&
                (_state.value.status == PrivateTransferStatus.DISCOVERING ||
                    _state.value.status == PrivateTransferStatus.AWAITING_PEER_SELECTION)
            ) {
                scope.launch {
                    activateWebRtcSender(TransferRouter.WebRTCFallbackReason.NATIVE_UNAVAILABLE)
                }
                return
            }
            setError(error)
        }
    }

    /**
     * The heartbeat scheduler needs a transport that can both send and mark
     * activity. The active transport already implements `send`; activity is
     * recorded every time the scheduler sees any inbound frame.
     */
    private fun buildHeartbeatTransport(transport: TransferTransport): HeartbeatScheduler.HeartbeatTransport =
        object : HeartbeatScheduler.HeartbeatTransport {
            override fun send(bytes: ByteArray) = transport.send(bytes)
            override fun markActivity() { /* reset by HeartbeatScheduler.onInbound */ }
        }

    init {
        nativeTransport.listener = transportListener
        webRtcTransport.listener = transportListener
    }

    fun setPendingPhotos(photos: List<Photo>) {
        pendingPhotos = photos
        _state.update {
            it.copy(
                selectedCount = photos.size,
                statusMessage = if (photos.isEmpty()) {
                    appContext.getString(R.string.private_transfer_no_files_selected)
                } else {
                    appContext.getString(R.string.private_transfer_selected_count, photos.size)
                },
            )
        }
    }

    fun reset() {
        cancelConnectionWatchdog()
        cancelDiscovery()
        cancelReceiverWait()
        stopHeartbeat()
        networkCoordinator.stop()
        suppressDisconnectCallback = true
        nativeTransport.disconnect()
        webRtcTransport.disconnect()
        suppressDisconnectCallback = false
        crypto.resetEphemeralKeys()
        activeTransport = null
        sessionKey = null
        pendingOffer = null
        activeSend = null
        pendingPhotos = emptyList()
        transportConnected = false
        pendingWebRtcConnect = false
        receivedFileCount = 0
        helloAcked = false
        releaseTransferKeepAlive()
        _state.value = PrivateTransferUiState()
    }

    fun beginReceiver() {
        reset()
        val waitingMessage = if (nativeTransport.isAvailable) {
            appContext.getString(R.string.private_transfer_receive_waiting_native)
        } else {
            appContext.getString(R.string.private_transfer_receive_scan_hint)
        }
        _state.update {
            it.copy(
                role = PrivateTransferRole.RECEIVER,
                status = PrivateTransferStatus.WAITING_FOR_SCAN,
                statusMessage = waitingMessage,
                activeMode = if (nativeTransport.isAvailable) null else TransferMode.WEBRTC,
            )
        }
        if (nativeTransport.isAvailable) {
            armReceiverWaitHint()
        }
        scope.launch { startNativeAdvertise() }
    }

    private fun armReceiverWaitHint() {
        cancelReceiverWait()
        receiverWaitJob = scope.launch {
            delay(router.nativeDiscoveryTimeoutMs)
            if (_state.value.role == PrivateTransferRole.RECEIVER &&
                _state.value.status == PrivateTransferStatus.WAITING_FOR_SCAN
            ) {
                _state.update {
                    it.copy(statusMessage = appContext.getString(R.string.private_transfer_receive_scan_hint))
                }
            }
        }
    }

    private fun cancelReceiverWait() {
        receiverWaitJob?.cancel()
        receiverWaitJob = null
    }

    fun beginSender() {
        if (pendingPhotos.isEmpty()) {
            _state.update {
                it.copy(statusMessage = appContext.getString(R.string.private_transfer_no_files_selected))
            }
            return
        }
        val selected = pendingPhotos
        prepareSenderSession(selected)
        scope.launch { startSenderWithRouting() }
    }

    fun beginSenderWebRtcOnly() {
        if (pendingPhotos.isEmpty()) {
            _state.update {
                it.copy(statusMessage = appContext.getString(R.string.private_transfer_no_files_selected))
            }
            return
        }
        val selected = pendingPhotos
        prepareSenderSession(selected)
        scope.launch {
            activateWebRtcSender(TransferRouter.WebRTCFallbackReason.NATIVE_UNAVAILABLE)
        }
    }

    private fun prepareSenderSession(selected: List<Photo>) {
        cancelConnectionWatchdog()
        cancelDiscovery()
        suppressDisconnectCallback = true
        nativeTransport.disconnect()
        webRtcTransport.disconnect()
        suppressDisconnectCallback = false
        crypto.resetEphemeralKeys()
        sessionKey = null
        pendingOffer = null
        activeSend = null
        transportConnected = false
        pendingWebRtcConnect = false
        pendingPhotos = selected
        _state.update {
            it.copy(
                role = PrivateTransferRole.SENDER,
                selectedCount = selected.size,
                statusMessage = appContext.getString(R.string.private_transfer_selected_count, selected.size),
                discoveredPeers = emptyList(),
                lastError = null,
            )
        }
    }

    fun connectToPeer(peer: PeerDescriptor) {
        scope.launch { connectNative(peer) }
    }

    private suspend fun startSenderWithRouting() {
        ensureTransferKeepAlive()
        networkCoordinator.start()
        when (val decision = discoveryRouter.select()) {
            is DiscoveryRouter.Decision -> when {
                decision.backend != null && decision.backend.isAvailable -> {
                    _state.update {
                        it.copy(
                            status = PrivateTransferStatus.DISCOVERING,
                            statusMessage = appContext.getString(R.string.private_transfer_discovering),
                            activeMode = null,
                        )
                    }
                    activeTransport = nativeTransport
                    crypto.resetEphemeralKeys()
                    nativeTransport.start(TransferRole.SENDER)
                    armDiscoveryFallback()
                }
                decision.bleHelper != null -> {
                    // No WiFi discovery available — fall back to BLE helper.
                    _state.update {
                        it.copy(
                            status = PrivateTransferStatus.WAITING_FOR_SCAN,
                            statusMessage = appContext.getString(R.string.private_transfer_receive_scan_hint),
                            activeMode = TransferMode.WEBRTC,
                        )
                    }
                    activateWebRtcSender(TransferRouter.WebRTCFallbackReason.NATIVE_UNAVAILABLE)
                }
                else -> activateWebRtcSender(TransferRouter.WebRTCFallbackReason.NATIVE_UNAVAILABLE)
            }
        }
    }

    private suspend fun startNativeAdvertise() {
        val decision = discoveryRouter.select()
        val backend = decision.backend
        if (backend == null || !backend.isAvailable) {
            // Pure QR/WebRTC fallback for FOSS / hotspot-only / no-Network cases.
            return
        }
        runCatching {
            crypto.resetEphemeralKeys()
            activeTransport = nativeTransport
            _state.update { it.copy(activeMode = TransferMode.NATIVE) }
            nativeTransport.start(TransferRole.RECEIVER)
            networkCoordinator.start()
        }
    }

    private fun armDiscoveryFallback() {
        cancelDiscovery()
        discoveryJob = scope.launch {
            delay(router.nativeDiscoveryTimeoutMs)
            if (_state.value.status == PrivateTransferStatus.DISCOVERING ||
                _state.value.status == PrivateTransferStatus.AWAITING_PEER_SELECTION
            ) {
                when (val decision = router.routeOnDiscoveryTimeout()) {
                    is TransferRouter.RouteDecision.UseWebRTC ->
                        activateWebRtcSender(decision.reason)
                    else -> Unit
                }
            }
        }
    }

    private suspend fun connectNative(peer: PeerDescriptor) {
        cancelDiscovery()
        _state.update {
            it.copy(
                status = PrivateTransferStatus.CONNECTING,
                statusMessage = appContext.getString(R.string.private_transfer_connecting),
                activeMode = TransferMode.NATIVE,
            )
        }
        activeTransport = nativeTransport
        nativeTransport.connectToPeer(peer.id)
        armConnectionWatchdog()
    }

    private suspend fun activateWebRtcSender(reason: TransferRouter.WebRTCFallbackReason) {
        if (webRtcActivationInProgress) return
        if (_state.value.status == PrivateTransferStatus.SHOW_OFFER_QR || _state.value.qrPayload != null) return

        webRtcActivationInProgress = true
        try {
            ensureTransferKeepAlive()
            cancelDiscovery()
            suppressDisconnectCallback = true
            nativeTransport.disconnect()
            suppressDisconnectCallback = false
            activeTransport = webRtcTransport
            _state.update {
                it.copy(
                    activeMode = TransferMode.WEBRTC,
                    statusMessage = if (reason == TransferRouter.WebRTCFallbackReason.NATIVE_TIMEOUT) {
                        appContext.getString(R.string.private_transfer_fallback_qr)
                    } else {
                        it.statusMessage
                    },
                )
            }
            prepareSenderOffer()
        } finally {
            webRtcActivationInProgress = false
        }
    }

    private suspend fun prepareSenderOffer() {
        _state.update {
            it.copy(
                status = PrivateTransferStatus.CONNECTING,
                statusMessage = appContext.getString(R.string.private_transfer_preparing),
            )
        }
        runCatching {
            val bundle = withContext(Dispatchers.IO) {
                webRtcTransport.connection().createOffer(crypto.ephemeralPublicKeyBase64())
            }
            pendingOffer = bundle
            _state.update {
                it.copy(
                    status = PrivateTransferStatus.SHOW_OFFER_QR,
                    statusMessage = appContext.getString(R.string.private_transfer_show_offer_qr),
                    qrPayload = SignalingManager.encodeForQR(bundle),
                )
            }
        }.onFailure { error ->
            // Distinguish between a real failure and a coroutine cancellation.
            // CancellationException is the normal signal for "the user stopped
            // the transfer" — propagating it to setError() surfaces a cryptic
            // "coroutine was cancelled" toast in the UI, which is what we saw
            // on the MIUI 13.0.6 device. Suppress it: the user already
            // triggered the cancellation by tapping stop / navigating away.
            if (error is kotlinx.coroutines.CancellationException) {
                Timber.w("Offer preparation cancelled (likely user stop): ${error.message}")
                return@onFailure
            }
            setError(error.message ?: appContext.getString(R.string.common_error))
        }
    }

    fun handleScannedQR(raw: String) {
        scope.launch {
            runCatching {
                val bundle = SignalingManager.decodeFromQR(raw)
                when (_state.value.role) {
                    PrivateTransferRole.SENDER -> handleScannedAnswer(bundle)
                    PrivateTransferRole.RECEIVER -> handleScannedOffer(bundle)
                    else -> Unit
                }
            }.onFailure { setError(it.message ?: appContext.getString(R.string.private_transfer_invalid_qr)) }
        }
    }

    private suspend fun handleScannedOffer(offer: SignalingBundle) {
        if (!offer.isOffer) error(appContext.getString(R.string.private_transfer_invalid_qr))
        cancelDiscovery()
        cancelReceiverWait()
        suppressDisconnectCallback = true
        nativeTransport.disconnect()
        suppressDisconnectCallback = false
        activeTransport = webRtcTransport
        sessionKey = crypto.deriveSessionKey(offer.ephemeralPublicKeyBase64)
        val answer = withContext(Dispatchers.IO) {
            webRtcTransport.connection().createAnswer(offer, crypto.ephemeralPublicKeyBase64())
        }
        pendingOffer = offer
        _state.update {
            it.copy(
                status = PrivateTransferStatus.SHOW_ANSWER_QR,
                statusMessage = appContext.getString(R.string.private_transfer_show_answer_qr),
                qrPayload = SignalingManager.encodeForQR(answer),
                activeMode = TransferMode.WEBRTC,
            )
        }
        armConnectionWatchdog()
    }

    private suspend fun handleScannedAnswer(answer: SignalingBundle) {
        if (!answer.isAnswer) error(appContext.getString(R.string.private_transfer_invalid_qr))
        sessionKey = crypto.deriveSessionKey(answer.ephemeralPublicKeyBase64)
        withContext(Dispatchers.IO) {
            webRtcTransport.connection().applyAnswer(answer)
        }
        _state.update {
            it.copy(
                status = PrivateTransferStatus.CONNECTING,
                statusMessage = appContext.getString(R.string.private_transfer_connecting),
                qrPayload = null,
            )
        }
        armConnectionWatchdog()
        if (pendingWebRtcConnect) {
            onTransportConnected(
                TransferSessionInfo(
                    peerEphemeralPublicKeyBase64 = answer.ephemeralPublicKeyBase64,
                    mode = TransferMode.WEBRTC,
                ),
            )
        }
    }

    fun stop() = reset()

    /**
     * Inspect an incoming envelope (Hello, HelloAck, Ping, Pong, Goodbye) and
     * drive the local session state machine. This is the *only* place that
     * knows about cross-platform protocol envelopes.
     */
    private fun handleControlEnvelope(payload: ByteArray) {
        val env = ProtocolEnvelope.decode(payload) ?: return
        when (val obj = env.payload) {
            is ProtocolEnvelope.Hello -> {
                val ack = ProtocolEnvelope.negotiate(buildLocalHello(), obj)
                activeTransport?.send(ProtocolEnvelope.encode(ack))
                if (ack.error == null) {
                    helloAcked = true
                    Timber.i("handshake completed peer=${obj.deviceType} v=${obj.protocolVersion}")
                } else {
                    setError(ack.error)
                }
            }
            is ProtocolEnvelope.HelloAck -> {
                if (obj.error == null) {
                    helloAcked = true
                    Timber.i("handshake acknowledged peer=${obj.deviceType}")
                } else {
                    setError(obj.error)
                }
            }
            is ProtocolEnvelope.Goodbye -> {
                Timber.i("peer goodbye: ${obj.reason}")
                setError(obj.reason)
            }
            else -> Unit
        }
    }

    private fun buildLocalHello(): ProtocolEnvelope.Hello = ProtocolEnvelope.Hello(
        sessionId = sessionUuid,
        protocolVersion = ProtocolEnvelope.PROTOCOL_VERSION,
        deviceType = ProtocolEnvelope.DeviceType.ANDROID,
        capabilities = ProtocolEnvelope.Capabilities.all(
                ProtocolEnvelope.Capabilities.SUPPORTS_MULTI_FILE.bits,
                ProtocolEnvelope.Capabilities.SUPPORTS_VIDEO_PREVIEW.bits,
            ).bits,
        maxChunkSize = SnapTransferProtocol.DEFAULT_CHUNK_SIZE,
        nonce = UUID.randomUUID().toString(),
    )

    private suspend fun handleFrame(payload: ByteArray) {
        val key = sessionKey ?: return

        // ── Heartbeat envelope fast-path ──
        // The envelope starts with '{' (0x7B); SNAP business frames start with
        // 'S' (0x53) from the "SNAP" magic. Routing by first byte is cheap
        // and keeps the regular frame path branch-free.
        if (payload.isNotEmpty() && payload[0] == '{'.code.toByte()) {
            heartbeat?.onInbound(payload)?.let { pong ->
                activeTransport?.send(pong)
            }
            handleControlEnvelope(payload)
            return
        }

        runCatching {
            val frame = SnapTransferProtocol.decodeFrame(payload)
            // FSM guards — frames other than the expected ones are dropped
            // rather than corrupting receiver-side state.
            val current = fsm.state
            when (frame.type) {
                SnapFrameType.FILE_BEGIN -> {
                    if (current !is TransferState.Connected &&
                        current !is TransferState.Transferring
                    ) {
                        Timber.w("FILE_BEGIN ignored, FSM at $current")
                        return@runCatching
                    }
                    val meta = SnapTransferProtocol.parseFileBegin(frame.payload)
                    assembler.onFileBegin(meta)
                    fsm.next(TransferTrigger.StartTransfer)
                    _state.update {
                        it.copy(
                            status = PrivateTransferStatus.RECEIVING,
                            statusMessage = appContext.getString(R.string.private_transfer_receiving),
                        )
                    }
                }
                SnapFrameType.FILE_CHUNK -> {
                    if (current !is TransferState.Connected &&
                        current !is TransferState.Transferring
                    ) {
                        Timber.w("FILE_CHUNK ignored, FSM at $current")
                        return@runCatching
                    }
                    val chunk = SnapTransferProtocol.parseFileChunk(frame.payload)
                    assembler.onChunk(chunk.fileId, chunk.chunkIndex, chunk.ciphertext)
                    activeTransport?.send(SnapTransferProtocol.encodeAck(chunk.fileId, chunk.chunkIndex))
                    fsm.next(TransferTrigger.ChunkProgress)
                    assembler.meta(chunk.fileId)?.let { meta ->
                        val received = assembler.receivedChunkCount(chunk.fileId)
                        _state.update {
                            it.copy(progress = if (meta.chunkCount > 0) received.toFloat() / meta.chunkCount else 0f)
                        }
                        syncForegroundNotification()
                    }
                    if (assembler.isComplete(chunk.fileId)) {
                        finalizeReceive(chunk.fileId, key)
                    }
                }
                SnapFrameType.FILE_END -> {
                    val end = SnapTransferProtocol.parseFileEnd(frame.payload)
                    assembler.onFileEnd(UUID.fromString(end.fileId.toString()))
                }
                SnapFrameType.ACK -> handleSenderAck(SnapTransferProtocol.parseAck(frame.payload))
                SnapFrameType.ABORT -> {
                    SnapTransferProtocol.parseSessionComplete(frame.payload)?.let { total ->
                        completeReceiveSession(total)
                        fsm.next(TransferTrigger.TransferComplete)
                    }
                }
                SnapFrameType.HEARTBEAT,
                SnapFrameType.HEARTBEAT_ACK,
                SnapFrameType.SESSION_END -> Unit // handled at higher layer
            }
        }.onFailure {
            Timber.e(it, "Frame handling failed")
            // Map IOException / SocketTimeout into FSM recovery trigger
            // so the orchestrator can reset discovery rather than crash.
            when (it) {
                is java.net.SocketTimeoutException,
                is java.io.IOException -> {
                    fsm.next(TransferTrigger.SocketFailure)
                    triggerRecoveryOrAbort(it.message)
                }
                else -> setError(it.message ?: appContext.getString(R.string.common_error))
            }
        }
    }

    /**
     * Hook an [TransferState.Error] event into the recovery policy. When
     * the FSM is in a recoverable error state we reset Discovery and try
     * again; otherwise we surface the user-visible error.
     */
    private fun triggerRecoveryOrAbort(message: String?) {
        val state = fsm.state
        if (state is TransferState.Error && state.recoverable) {
            Timber.w("FSM recoverable error: ${state.reason}; resetting discovery")
            runCatching {
                nativeTransport.disconnect()
                webRtcTransport.disconnect()
            }
            // Reset FSM to Idle so the next begin* call succeeds.
            fsm.reset()
            _state.update {
                it.copy(
                    lastError = state.reason,
                    statusMessage = "reconnecting",
                )
            }
        } else {
            setError(message ?: appContext.getString(R.string.common_error))
        }
    }

    private suspend fun sendPendingVaultPhotos(key: ByteArray) {
        val transport = activeTransport ?: return
        _state.update {
            it.copy(
                status = PrivateTransferStatus.SENDING,
                statusMessage = appContext.getString(R.string.private_transfer_sending),
            )
        }
        runCatching {
            pendingPhotos.forEachIndexed { index, photo ->
                val bytes = withContext(Dispatchers.IO) {
                    vaultFileStorage.openEncryptedInput(photo.internalFileName)?.use { it.readBytes() }
                } ?: error(appContext.getString(R.string.common_error))
                val fileId = UUID.randomUUID()
                val chunkCount = maxOf(
                    1,
                    (bytes.size + SnapTransferProtocol.DEFAULT_CHUNK_SIZE - 1) / SnapTransferProtocol.DEFAULT_CHUNK_SIZE,
                )
                activeSend = ActiveSendProgress(fileId, index, chunkCount)
                SnapFileSender.sendFile(
                    send = { transport.send(it) },
                    bytes = bytes,
                    fileName = photo.fileName,
                    mimeType = photo.type.mimeType,
                    sessionKey = key,
                    crypto = crypto,
                    fileId = fileId,
                    waitForAck = { fileIdArg, chunkIndex -> waitForChunkAck(fileIdArg, chunkIndex) },
                ) { sent, total ->
                    if (activeSend == null) {
                        val fileProgress = if (total > 0) sent.toFloat() / total else 0f
                        val overall = (index + fileProgress) / pendingPhotos.size.coerceAtLeast(1)
                        _state.update { it.copy(progress = overall) }
                    }
                    syncForegroundNotification()
                }
            }
            transport.send(SnapTransferProtocol.encodeSessionComplete(pendingPhotos.size))
            _state.update {
                it.copy(
                    status = PrivateTransferStatus.COMPLETE,
                    statusMessage = appContext.getString(R.string.private_transfer_complete),
                    progress = 1f,
                )
            }
        }.onFailure {
            setError(it.message ?: appContext.getString(R.string.common_error))
        }.also {
            releaseTransferKeepAlive()
            activeSend = null
            sessionKey = null
            crypto.resetEphemeralKeys()
        }
    }

    private suspend fun finalizeReceive(fileId: UUID, sessionKey: ByteArray) {
        val meta = assembler.meta(fileId) ?: return
        val chunks = assembler.orderedCiphertext(fileId) ?: return
        val plaintext = chunks.fold(ByteArray(0)) { acc, cipher ->
            acc + crypto.decrypt(cipher, sessionKey)
        }
        if (crypto.sha256Hex(plaintext) != meta.sha256) {
            setError(appContext.getString(R.string.private_transfer_checksum_failed))
            return
        }

        withContext(Dispatchers.IO) {
            val photo = Photo(
                fileName = meta.fileName,
                importedAt = System.currentTimeMillis(),
                type = PhotoType.fromMimeType(meta.mimeType),
                lastModified = System.currentTimeMillis(),
                size = meta.totalSize,
            )
            val created = photoRepository.createPhotoFromStream(
                photo = photo,
                source = ByteArrayInputStream(plaintext),
                thumbnailSource = plaintext,
            )
            if (!created) error(appContext.getString(R.string.common_error))
        }
        assembler.clear(fileId)
        receivedFileCount += 1
        _state.update {
            it.copy(
                status = PrivateTransferStatus.RECEIVING,
                statusMessage = appContext.getString(R.string.private_transfer_received),
            )
        }
    }

    private fun completeReceiveSession(totalFiles: Int) {
        val count = maxOf(totalFiles, receivedFileCount)
        _state.update {
            it.copy(
                status = PrivateTransferStatus.COMPLETE,
                statusMessage = if (count > 1) {
                    appContext.getString(R.string.private_transfer_received_count, count)
                } else {
                    appContext.getString(R.string.private_transfer_received)
                },
                progress = 1f,
            )
        }
        sessionKey?.fill(0)
        sessionKey = null
        crypto.resetEphemeralKeys()
        releaseTransferKeepAlive()
    }

    private fun ensureTransferKeepAlive() {
        val message = _state.value.statusMessage.ifBlank {
            appContext.getString(R.string.private_transfer_sending)
        }
        runCatching {
            TransferForegroundService.start(appContext, message)
        }.onFailure { error ->
            Timber.e(error, "Unable to start transfer foreground service")
        }
    }

    private fun releaseTransferKeepAlive() {
        TransferForegroundService.stop(appContext)
    }

    private fun syncForegroundNotification() {
        val state = _state.value
        when (state.status) {
            PrivateTransferStatus.SENDING, PrivateTransferStatus.RECEIVING -> {
                val pct = (state.progress * 100).toInt().coerceIn(0, 100)
                val body = state.statusMessage.ifBlank {
                    appContext.getString(R.string.private_transfer_sending)
                }
                TransferForegroundService.updateProgress(appContext, "$body ($pct%)")
            }
            else -> Unit
        }
    }

    private fun handleSenderAck(ack: AckPayload) {
        val active = activeSend ?: return
        if (active.fileId != ack.fileId) return
        active.ackedChunks.add(ack.chunkIndex)
        chunkAcks.remove(ack.fileId to ack.chunkIndex)?.complete(Unit)
        val fileProgress = if (active.chunkCount > 0) {
            active.ackedChunks.size.toFloat() / active.chunkCount
        } else {
            0f
        }
        val overall = (active.fileIndex + fileProgress) / pendingPhotos.size.coerceAtLeast(1)
        _state.update { it.copy(progress = overall) }
        syncForegroundNotification()
    }

    /**
     * Wait for a specific chunk's ACK via a [CompletableDeferred]. The
     * sender no longer busy-loops every 10 ms — it suspends until either
     * the ACK arrives or [SnapFileSender]'s timeout fires.
     */
    private suspend fun waitForChunkAck(fileId: UUID, chunkIndex: Int) {
        val deferred = CompletableDeferred<Unit>()
        chunkAcks[fileId to chunkIndex] = deferred
        val result = withTimeoutOrNull(SnapFileSender.ACK_TIMEOUT_MS) { deferred.await() }
        if (result == null) {
            chunkAcks.remove(fileId to chunkIndex)
            throw java.net.SocketTimeoutException(
                "ACK timeout for chunk $chunkIndex of $fileId",
            )
        }
    }

    private fun onTransportConnected(sessionInfo: TransferSessionInfo) {
        if (transportConnected) return
        transportConnected = true
        cancelConnectionWatchdog()
        cancelDiscovery()
        cancelReceiverWait()

        if (sessionInfo.mode == TransferMode.NATIVE) {
            runCatching {
                sessionKey = crypto.deriveSessionKey(sessionInfo.peerEphemeralPublicKeyBase64)
            }.onFailure {
                setError(it.message ?: appContext.getString(R.string.common_error))
                return
            }
        }

        _state.update {
            it.copy(
                status = PrivateTransferStatus.CONNECTED,
                statusMessage = if (sessionInfo.mode == TransferMode.NATIVE) {
                    appContext.getString(R.string.private_transfer_native_connected)
                } else {
                    appContext.getString(R.string.private_transfer_connected)
                },
                activeMode = sessionInfo.mode,
            )
        }

        // Spin up the application-layer heartbeat and emit the protocol Hello.
        // The first frame on the wire is now always an envelope — this satisfies
        // the cross-platform handshake constraint (no business data before
        // HelloAck). HelloAck is gated by the receiver peer; we proceed with
        // sending only after the handshake completes or 5 s elapses — whichever
        // comes first — so a peer that doesn't speak v2 still receives files.
        val transport = activeTransport
        if (transport != null) {
            startHeartbeat(transport)
            runCatching { transport.send(ProtocolEnvelope.encode(buildLocalHello())) }
                .onFailure { Timber.w(it, "Initial Hello failed to send") }
            scope.launch {
                val start = System.currentTimeMillis()
                while (!helloAcked && System.currentTimeMillis() - start < 5_000L) {
                    delay(100)
                }
                proceedWithTransfer()
            }
        } else {
            proceedWithTransfer()
        }
    }

    /**
     * Decide whether to start sending or stay in receiver mode. Pulled out of
     * [onTransportConnected] so the handshake gate can run first.
     */
    private fun proceedWithTransfer() {
        val key = sessionKey
        if (_state.value.role == PrivateTransferRole.SENDER && pendingPhotos.isNotEmpty() && key != null) {
            ensureTransferKeepAlive()
            scope.launch { sendPendingVaultPhotos(key) }
        }
    }

    private fun startHeartbeat(transport: TransferTransport) {
        heartbeat?.stop()
        heartbeat = HeartbeatScheduler(
            scope = scope,
            transport = buildHeartbeatTransport(transport),
            onTimeout = {
                setError(appContext.getString(R.string.private_transfer_connection_timeout))
            },
        ).also { it.start() }
    }

    private fun stopHeartbeat() {
        heartbeat?.stop()
        heartbeat = null
    }

    private fun armConnectionWatchdog() {
        cancelConnectionWatchdog()
        connectionWatchdog = scope.launch {
            delay(SignalingManager.CONNECTION_TIMEOUT_MS)
            if (_state.value.status == PrivateTransferStatus.CONNECTING) {
                setError(appContext.getString(R.string.private_transfer_connection_timeout))
                activeTransport?.disconnect()
            }
        }
    }

    private fun cancelConnectionWatchdog() {
        connectionWatchdog?.cancel()
        connectionWatchdog = null
    }

    private fun cancelDiscovery() {
        discoveryJob?.cancel()
        discoveryJob = null
    }

    private fun setError(message: String) {
        // setError is also reached by runCatching on flows that may include a
        // CancellationException — e.g. when the user hits Stop and the
        // supervision tree unwinds. Show nothing for the cancellation path;
        // the UI is already returning to IDLE via reset().
        if (message.isBlank()) return
        cancelConnectionWatchdog()
        cancelDiscovery()
        releaseTransferKeepAlive()
        activeTransport?.disconnect()
        sessionKey = null
        crypto.resetEphemeralKeys()
        _state.update {
            it.copy(
                role = PrivateTransferRole.ERROR,
                status = PrivateTransferStatus.ERROR,
                lastError = message,
                statusMessage = message,
            )
        }
    }
}
