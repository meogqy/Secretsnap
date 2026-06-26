/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer.core

enum class TransferPlatform { IOS, ANDROID, UNKNOWN }

enum class TransferMode { NATIVE, WEBRTC }

enum class TransferRole { SENDER, RECEIVER }

data class PeerDescriptor(
    val id: String,
    val displayName: String,
    val platform: TransferPlatform,
    val supportedModes: Set<TransferMode>,
    val ephemeralPublicKeyBase64: String? = null,
)

data class TransferSessionInfo(
    val peerEphemeralPublicKeyBase64: String,
    val mode: TransferMode,
)
