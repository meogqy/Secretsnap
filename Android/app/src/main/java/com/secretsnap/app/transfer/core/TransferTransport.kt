/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.core

interface TransferTransport {
    val mode: TransferMode
    var listener: TransferTransportListener?

    suspend fun start(role: TransferRole)
    fun send(data: ByteArray)
    fun disconnect()
}

interface TransferTransportListener {
    fun onPeerDiscovered(peer: PeerDescriptor) {}
    fun onConnected(peer: PeerDescriptor, sessionInfo: TransferSessionInfo) {}
    fun onFrame(data: ByteArray) {}
    fun onDisconnected(error: String?) {}
}

interface NativeTransferTransport : TransferTransport {
    val isAvailable: Boolean
    fun connectToPeer(peerId: String)
}
