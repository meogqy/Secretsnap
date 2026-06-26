/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

data class NearbyCallbacks(
    val onEndpointFound: (endpointId: String, endpointName: String) -> Unit = { _, _ -> },
    val onConnected: (endpointId: String) -> Unit = {},
    val onPayload: (endpointId: String, ByteArray) -> Unit = { _, _ -> },
    val onError: (String) -> Unit = {},
)

interface NativeNearbyConnection {
    val isAvailable: Boolean

    fun startAdvertising(callbacks: NearbyCallbacks)

    fun startDiscovery(callbacks: NearbyCallbacks)

    fun connectToEndpoint(endpointId: String, endpointName: String)

    fun sendPayload(bytes: ByteArray)

    fun stop()
}
