/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.Manifest
import android.content.Context
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.ui.platform.ComposeView
import androidx.fragment.app.Fragment
import androidx.fragment.app.viewModels
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.fragment.findNavController
import coil.ImageLoader
import com.secretsnap.app.other.IntentGuards
import com.secretsnap.app.security.permissions.AppPermissions
import com.secretsnap.app.security.permissions.PermissionGuard
import com.secretsnap.app.security.permissions.VendorFlavor
import com.secretsnap.app.transcoding.compose.LocalEncryptedImageLoader
import com.secretsnap.app.transcoding.di.EncryptedImageLoader
import com.secretsnap.app.transfer.strategy.NativeTransferTransportImpl
import com.secretsnap.app.ui.theme.AppTheme
import dagger.hilt.android.AndroidEntryPoint
import javax.inject.Inject

@AndroidEntryPoint
class PrivateTransferFragment : Fragment() {

    private val viewModel: PrivateTransferViewModel by viewModels()

    @EncryptedImageLoader
    @Inject
    lateinit var encryptedImageLoader: ImageLoader

    @Inject
    lateinit var nativeTransfer: NativeTransferTransportImpl

    private enum class PendingTransferAction { SENDER, RECEIVER }

    private var pendingAction: PendingTransferAction? = null
    private var pendingAfterNearbyPermissions: (() -> Unit)? = null

    private val cameraPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        if (granted) {
            launchScanner()
            return@registerForActivityResult
        }
        // Permanently denied on MIUI 13+ / HarmonyOS → open settings rather than
        // looping a launcher that will no-op. The user can come back to retry.
        val activity = activity ?: return@registerForActivityResult
        if (PermissionGuard.shouldOpenSettings(activity, AppPermissions.camera)) {
            runCatching {
                startActivity(IntentGuards.appSettingsIntent(requireContext()))
            }
        }
    }

    private val notificationPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { /* result handled by transfer screen */ }

    private val nearbyPermissions = registerForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions(),
    ) { _ ->
        val granted = TransferNearbyPermissions.hasAll(requireContext())
        val action = pendingAfterNearbyPermissions
        val kind = pendingAction
        pendingAfterNearbyPermissions = null
        pendingAction = null
        if (granted) {
            action?.invoke()
        } else {
            when (kind) {
                PendingTransferAction.SENDER -> viewModel.startSenderWebRtcOnly()
                PendingTransferAction.RECEIVER -> viewModel.startReceiver()
                null -> Unit
            }
        }
    }

    private val scannerLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult(),
    ) { result ->
        val code = result.data?.getStringExtra(QRScannerActivity.EXTRA_RESULT)
        if (!code.isNullOrBlank()) {
            viewModel.handleScannedQR(code)
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?,
    ): View = ComposeView(requireContext()).apply {
        setContent {
            val vaultPhotos by viewModel.vaultPhotos.collectAsStateWithLifecycle()
            AppTheme {
                CompositionLocalProvider(
                    LocalEncryptedImageLoader provides encryptedImageLoader,
                ) {
                    PrivateTransferScreen(
                        viewModel = viewModel,
                        vaultPhotos = vaultPhotos,
                        onNavigateUp = { findNavController().navigateUp() },
                        onScanQR = { requestScan() },
                        onStartSender = {
                            ensureNotificationPermission()
                            withNearbyPermissions(PendingTransferAction.SENDER) {
                                viewModel.startSender()
                            }
                        },
                        onStartReceiver = {
                            ensureNotificationPermission()
                            withNearbyPermissions(PendingTransferAction.RECEIVER) {
                                viewModel.startReceiver()
                            }
                        },
                    )
                }
            }
        }
    }

    private fun withNearbyPermissions(
        action: PendingTransferAction,
        onGranted: () -> Unit,
    ) {
        if (!nativeTransfer.isAvailable) {
            onGranted()
            return
        }
        if (TransferNearbyPermissions.hasAll(requireContext())) {
            onGranted()
            return
        }
        pendingAction = action
        pendingAfterNearbyPermissions = onGranted
        nearbyPermissions.launch(TransferNearbyPermissions.required)
    }

    private fun requestScan() {
        when {
            PermissionGuard.hasPermission(requireContext(), AppPermissions.camera) -> launchScanner()
            else -> {
                val activity = activity
                if (activity != null &&
                    PermissionGuard.shouldOpenSettings(activity, AppPermissions.camera)
                ) {
                    // Don't even attempt the launcher if the OS will silently
                    // decline — route the user to settings to enable the camera.
                    runCatching {
                        startActivity(IntentGuards.appSettingsIntent(requireContext()))
                    }
                    return
                }
                cameraPermission.launch(AppPermissions.camera)
            }
        }
    }

    /**
     * POST_NOTIFICATIONS was added in API 33 (Android 13). On lower API levels
     * the permission is granted automatically and the launcher short-circuits.
     *
     * On MIUI 13 the dialog takes ~250 ms to commit, so we re-check the state
     * after [VendorFlavor.PERMISSION_CONFIRMATION_DELAY_MS] before giving up.
     */
    private fun ensureNotificationPermission() {
        if (!PermissionGuard.hasPermission(requireContext(), AppPermissions.postNotifications)) {
            notificationPermission.launch(AppPermissions.postNotifications)
            if (VendorFlavor.isMiui) {
                view?.postDelayed({
                    if (PermissionGuard.hasPermission(
                            requireContext(),
                            AppPermissions.postNotifications,
                        )
                    ) {
                        // Late grant — service is allowed to start; nothing to do,
                        // the caller is now free to call TransferForegroundService.start().
                    }
                }, VendorFlavor.PERMISSION_CONFIRMATION_DELAY_MS)
            }
        }
    }

    private fun launchScanner() {
        scannerLauncher.launch(QRScannerActivity.intent(requireContext()))
    }
}
