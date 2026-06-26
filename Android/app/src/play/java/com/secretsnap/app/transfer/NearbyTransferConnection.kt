/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.content.Context
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.ConnectionsStatusCodes
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import com.google.android.gms.nearby.connection.Strategy
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class NearbyTransferConnection @Inject constructor(
    @ApplicationContext context: Context,
) : NativeNearbyConnection {

    override val isAvailable: Boolean = true

    private val connectionsClient: ConnectionsClient = Nearby.getConnectionsClient(context)
    private var callbacks: NearbyCallbacks = NearbyCallbacks()
    private var activeEndpointId: String? = null
    private val endpointNames = mutableMapOf<String, String>()

    private val payloadCallback = object : PayloadCallback() {
        override fun onPayloadReceived(endpointId: String, payload: Payload) {
            if (payload.type == Payload.Type.BYTES) {
                payload.asBytes()?.let { callbacks.onPayload(endpointId, it) }
            }
        }

        override fun onPayloadTransferUpdate(endpointId: String, update: PayloadTransferUpdate) = Unit
    }

    private val connectionLifecycleCallback = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpointId: String, info: ConnectionInfo) {
            endpointNames[endpointId] = info.endpointName
            connectionsClient.acceptConnection(endpointId, payloadCallback)
        }

        override fun onConnectionResult(endpointId: String, result: ConnectionResolution) {
            if (result.status.statusCode == ConnectionsStatusCodes.STATUS_OK) {
                activeEndpointId = endpointId
                callbacks.onConnected(endpointId)
            } else {
                callbacks.onError("Connection failed: ${result.status.statusCode}")
            }
        }

        override fun onDisconnected(endpointId: String) {
            if (activeEndpointId == endpointId) activeEndpointId = null
        }
    }

    override fun startAdvertising(callbacks: NearbyCallbacks) {
        this.callbacks = callbacks
        connectionsClient.startAdvertising(
            "SecretSnap",
            SERVICE_ID,
            connectionLifecycleCallback,
            AdvertisingOptions.Builder().setStrategy(Strategy.P2P_POINT_TO_POINT).build(),
        ).addOnFailureListener { callbacks.onError(it.message ?: "Advertising failed") }
    }

    override fun startDiscovery(callbacks: NearbyCallbacks) {
        this.callbacks = callbacks
        connectionsClient.startDiscovery(
            SERVICE_ID,
            object : EndpointDiscoveryCallback() {
                override fun onEndpointFound(endpointId: String, info: DiscoveredEndpointInfo) {
                    endpointNames[endpointId] = info.endpointName
                    callbacks.onEndpointFound(endpointId, info.endpointName)
                }

                override fun onEndpointLost(endpointId: String) = Unit
            },
            DiscoveryOptions.Builder().setStrategy(Strategy.P2P_POINT_TO_POINT).build(),
        ).addOnFailureListener { callbacks.onError(it.message ?: "Discovery failed") }
    }

    override fun connectToEndpoint(endpointId: String, endpointName: String) {
        connectionsClient.requestConnection(
            endpointName,
            endpointId,
            connectionLifecycleCallback,
        ).addOnFailureListener { callbacks.onError(it.message ?: "Connection request failed") }
    }

    override fun sendPayload(bytes: ByteArray) {
        val endpointId = activeEndpointId ?: return
        connectionsClient.sendPayload(endpointId, Payload.fromBytes(bytes))
    }

    override fun stop() {
        connectionsClient.stopAllEndpoints()
        activeEndpointId = null
        endpointNames.clear()
    }

    companion object {
        private const val SERVICE_ID = "com.secretsnap.app.PRIVATE_TRANSFER"
    }
}
