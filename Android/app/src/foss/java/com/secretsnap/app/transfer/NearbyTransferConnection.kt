/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.content.Context
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class NearbyTransferConnection @Inject constructor(
    @Suppress("UNUSED_PARAMETER") @ApplicationContext context: Context,
) : NativeNearbyConnection {

    override val isAvailable: Boolean = false

    override fun startAdvertising(callbacks: NearbyCallbacks) {
        callbacks.onError("Nearby Connections is not available in the FOSS build")
    }

    override fun startDiscovery(callbacks: NearbyCallbacks) {
        callbacks.onError("Nearby Connections is not available in the FOSS build")
    }

    override fun connectToEndpoint(endpointId: String, endpointName: String) = Unit

    override fun sendPayload(bytes: ByteArray) = Unit

    override fun stop() = Unit
}
