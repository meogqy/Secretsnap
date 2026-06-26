/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.graphics.Bitmap
import android.graphics.Color
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.google.zxing.BarcodeFormat
import com.google.zxing.qrcode.QRCodeWriter
import com.secretsnap.app.R
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.transfer.core.PeerDescriptor
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import timber.log.Timber

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PrivateTransferScreen(
    viewModel: PrivateTransferViewModel,
    vaultPhotos: List<Photo>,
    onNavigateUp: () -> Unit,
    onScanQR: () -> Unit,
    onStartSender: () -> Unit = { viewModel.startSender() },
    onStartReceiver: () -> Unit = { viewModel.startReceiver() },
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    PrivateTransferScreenContent(
        uiState = uiState,
        vaultPhotos = vaultPhotos,
        onNavigateUp = onNavigateUp,
        onScanQR = onScanQR,
        onStartSender = onStartSender,
        onStartReceiver = onStartReceiver,
        onStop = { viewModel.stop() },
        onConnectPeer = { viewModel.connectToPeer(it) },
        onSetPendingPhotos = { viewModel.setPendingPhotos(it) },
    )
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PrivateTransferScreenContent(
    uiState: PrivateTransferUiState,
    vaultPhotos: List<Photo>,
    onNavigateUp: () -> Unit,
    onScanQR: () -> Unit,
    onStartSender: () -> Unit,
    onStartReceiver: () -> Unit,
    onStop: () -> Unit,
    onConnectPeer: (PeerDescriptor) -> Unit,
    onSetPendingPhotos: (List<Photo>) -> Unit,
) {
    var showVaultPicker by remember { mutableStateOf(false) }
    var pickerSelection by remember { mutableStateOf(setOf<String>()) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.private_transfer_title)) },
                navigationIcon = {
                    IconButton(onClick = onNavigateUp) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(R.string.common_cancel),
                        )
                    }
                },
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(16.dp)
                .testTag("transfer.screen"),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(
                text = stringResource(R.string.private_transfer_summary),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )

            Text(
                text = stringResource(R.string.private_transfer_how_to_title),
                style = MaterialTheme.typography.titleSmall,
            )
            if (uiState.role == PrivateTransferRole.RECEIVER) {
                StepText(R.string.private_transfer_receive_step1)
                StepText(R.string.private_transfer_receive_step2)
                StepText(R.string.private_transfer_receive_step3)
            } else {
                StepText(R.string.private_transfer_send_step1)
                StepText(R.string.private_transfer_send_step2)
                StepText(R.string.private_transfer_send_step3)
            }

            if (uiState.selectedCount > 0) {
                HorizontalDivider()
                Text(
                    text = stringResource(R.string.private_transfer_selected_count, uiState.selectedCount),
                    style = MaterialTheme.typography.bodyMedium,
                )
            }

            HorizontalDivider()
            Text(
                text = stringResource(R.string.private_transfer_status),
                style = MaterialTheme.typography.titleSmall,
            )
            uiState.activeMode?.let { mode ->
                Text(
                    text = stringResource(
                        if (mode == com.secretsnap.app.transfer.core.TransferMode.NATIVE) {
                            R.string.private_transfer_mode_native
                        } else {
                            R.string.private_transfer_mode_webrtc
                        },
                    ),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            Text(
                text = uiState.statusMessage.ifBlank { stringResource(R.string.private_transfer_idle) },
                style = MaterialTheme.typography.bodyLarge,
            )

            if (uiState.status == PrivateTransferStatus.DISCOVERING) {
                CircularProgressIndicator(
                    modifier = Modifier.align(Alignment.CenterHorizontally),
                )
            }

            if (uiState.status == PrivateTransferStatus.AWAITING_PEER_SELECTION &&
                uiState.discoveredPeers.isNotEmpty()
            ) {
                HorizontalDivider()
                Text(
                    text = stringResource(R.string.private_transfer_select_peer),
                    style = MaterialTheme.typography.titleSmall,
                )
                uiState.discoveredPeers.forEach { peer ->
                    Button(
                        onClick = { onConnectPeer(peer) },
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Text(peer.displayName)
                    }
                }
            }

            if (uiState.progress > 0f) {
                LinearProgressIndicator(
                    progress = { uiState.progress },
                    modifier = Modifier.fillMaxWidth(),
                )
            }

            uiState.lastError?.let { error ->
                Text(text = error, color = MaterialTheme.colorScheme.error)
            }

            uiState.qrPayload?.let { payload ->
                HorizontalDivider()
                Text(
                    text = stringResource(R.string.private_transfer_qr),
                    style = MaterialTheme.typography.titleSmall,
                )
                // Render the QR off the main thread. A 512x512 QR is 262 144
                // setPixel() calls — doing that inside the Composable on the
                // UI thread races with the StateFlow collection and can throw
                // CancellationException, which then surfaces as the cryptic
                // "coroutine was cancelled" toast the user reported.
                val bitmap by produceState<Bitmap?>(initialValue = null, key1 = payload) {
                    value = withContext(Dispatchers.Default) {
                        runCatching { encodeQrBitmap(payload, 512) }
                            .onFailure { Timber.w(it, "QR encoding failed") }
                            .getOrNull()
                    }
                }
                val current = bitmap
                if (current != null) {
                    Image(
                        bitmap = current.asImageBitmap(),
                        contentDescription = stringResource(R.string.private_transfer_qr),
                        modifier = Modifier
                            .size(240.dp)
                            .align(Alignment.CenterHorizontally),
                    )
                } else {
                    Box(
                        modifier = Modifier
                            .size(240.dp)
                            .align(Alignment.CenterHorizontally),
                        contentAlignment = Alignment.Center,
                    ) {
                        CircularProgressIndicator()
                    }
                }
            }

            HorizontalDivider()
            Text(
                text = stringResource(R.string.private_transfer_actions),
                style = MaterialTheme.typography.titleSmall,
            )

            Button(
                onClick = {
                    pickerSelection = emptySet()
                    showVaultPicker = true
                },
                modifier = Modifier.fillMaxWidth().testTag("transfer.selectVault"),
            ) {
                Text(stringResource(R.string.private_transfer_select_vault))
            }

            Button(
                onClick = onStartReceiver,
                modifier = Modifier.fillMaxWidth().testTag("transfer.receive"),
            ) {
                Text(stringResource(R.string.private_transfer_receive))
            }

            Button(
                onClick = {
                    if (uiState.selectedCount == 0) {
                        showVaultPicker = true
                    } else {
                        onStartSender()
                    }
                },
                modifier = Modifier.fillMaxWidth().testTag("transfer.send"),
            ) {
                Text(stringResource(R.string.private_transfer_send))
            }

            if (shouldShowScanInvite(uiState)) {
                Button(onClick = onScanQR, modifier = Modifier.fillMaxWidth().testTag("transfer.scanInvite")) {
                    Text(stringResource(R.string.private_transfer_scan_invite))
                }
            }

            if (shouldShowScanAnswer(uiState)) {
                Button(onClick = onScanQR, modifier = Modifier.fillMaxWidth().testTag("transfer.scanAnswer")) {
                    Text(stringResource(R.string.private_transfer_scan_answer))
                }
            }

            Button(
                onClick = onStop,
                modifier = Modifier.fillMaxWidth().testTag("transfer.stop"),
            ) {
                Text(stringResource(R.string.private_transfer_stop))
            }
        }
    }

    if (showVaultPicker) {
        TransferVaultPickerSheet(
            photos = vaultPhotos,
            selectedUuids = pickerSelection,
            onToggle = { uuid ->
                pickerSelection = if (pickerSelection.contains(uuid)) {
                    pickerSelection - uuid
                } else {
                    pickerSelection + uuid
                }
            },
            onDismiss = { showVaultPicker = false },
            onConfirm = {
                val selected = vaultPhotos.filter { pickerSelection.contains(it.uuid) }
                onSetPendingPhotos(selected)
                showVaultPicker = false
            },
        )
    }
}

@Composable
private fun StepText(stringRes: Int) {
    Text(
        text = stringResource(stringRes),
        style = MaterialTheme.typography.bodyMedium,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
    )
}

private fun encodeQrBitmap(content: String, size: Int): Bitmap {
    val matrix = QRCodeWriter().encode(content, BarcodeFormat.QR_CODE, size, size)
    val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.RGB_565)
    for (x in 0 until size) {
        for (y in 0 until size) {
            bitmap.setPixel(x, y, if (matrix[x, y]) Color.BLACK else Color.WHITE)
        }
    }
    return bitmap
}

internal fun shouldShowScanInvite(uiState: PrivateTransferUiState): Boolean =
    uiState.role == PrivateTransferRole.RECEIVER &&
        (uiState.status == PrivateTransferStatus.WAITING_FOR_SCAN ||
            uiState.status == PrivateTransferStatus.SHOW_ANSWER_QR)

internal fun shouldShowScanAnswer(uiState: PrivateTransferUiState): Boolean =
    uiState.role == PrivateTransferRole.SENDER &&
        (uiState.status == PrivateTransferStatus.SHOW_OFFER_QR ||
            uiState.status == PrivateTransferStatus.CONNECTED)
