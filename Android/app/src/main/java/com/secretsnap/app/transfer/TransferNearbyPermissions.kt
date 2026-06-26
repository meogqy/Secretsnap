/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.Manifest
import android.content.Context
import android.os.Build
import com.secretsnap.app.security.permissions.PermissionGuard

object TransferNearbyPermissions {
    val required: Array<String>
        get() = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // API 31+ (S) split Bluetooth into SCAN and CONNECT. Both are
                // runtime permissions; missing either means Nearby will
                // throw SecurityException on start().
                add(Manifest.permission.BLUETOOTH_SCAN)
                add(Manifest.permission.BLUETOOTH_CONNECT)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                // API 33+ replaced ACCESS_FINE_LOCATION for Wi-Fi proximity
                // discovery with the dedicated NEARBY_WIFI_DEVICES permission.
                add(Manifest.permission.NEARBY_WIFI_DEVICES)
            } else {
                add(Manifest.permission.ACCESS_FINE_LOCATION)
            }
        }.toTypedArray()

    /**
     * Returns true when every Nearby-required permission is currently granted.
     *
     * Routed through [PermissionGuard] so all entry points share the same
     * fallback behaviour: on MIUI / HarmonyOS where a permission can be
     * silently revoked after a background kill, this method will return false
     * and the caller is expected to fall back to WebRTC.
     */
    fun hasAll(context: Context): Boolean = PermissionGuard.hasAll(context, required.toList())
}
