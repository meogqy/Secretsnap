/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.capture.ui

import android.content.pm.PackageManager
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Videocam
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import com.secretsnap.app.R

data class VaultCaptureLaunchers(
    val onLaunchPhoto: () -> Unit,
    val onLaunchVideo: () -> Unit,
)

@Composable
fun QuickCaptureMenu(
    onPhoto: () -> Unit,
    onVideo: () -> Unit,
    onAudio: () -> Unit,
    modifier: Modifier = Modifier,
) {
    var expanded by remember { mutableStateOf(false) }
    IconButton(onClick = { expanded = true }, modifier = modifier.testTag("capture.add.menu")) {
        Icon(
            imageVector = Icons.Default.Add,
            contentDescription = stringResource(R.string.capture_add_menu),
            tint = MaterialTheme.colorScheme.primary,
        )
    }
    DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
        DropdownMenuItem(
            text = { Text(stringResource(R.string.capture_take_photo)) },
            leadingIcon = { Icon(Icons.Default.CameraAlt, contentDescription = null) },
            onClick = {
                expanded = false
                onPhoto()
            },
        )
        DropdownMenuItem(
            text = { Text(stringResource(R.string.capture_take_video)) },
            leadingIcon = { Icon(Icons.Default.Videocam, contentDescription = null) },
            onClick = {
                expanded = false
                onVideo()
            },
        )
        DropdownMenuItem(
            text = { Text(stringResource(R.string.capture_record_audio)) },
            leadingIcon = { Icon(Icons.Default.Mic, contentDescription = null) },
            onClick = {
                expanded = false
                onAudio()
            },
        )
    }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun ContentValiditySheet(
    validityDays: Int,
    onValidityDaysChange: (Int) -> Unit,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit,
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val presets = listOf(1, 7, 30, 90, 180, 365, 720)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp, vertical = 8.dp)
                .testTag("capture.validity.sheet"),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text(
                text = stringResource(R.string.content_validity_title),
                style = MaterialTheme.typography.titleLarge,
            )
            Text(
                text = stringResource(R.string.content_validity_summary),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Text(
                text = stringResource(R.string.content_validity_days_label),
                style = MaterialTheme.typography.titleSmall,
            )
            Text(
                text = stringResource(R.string.content_validity_days_format, validityDays),
                style = MaterialTheme.typography.headlineSmall,
            )
            Text(
                text = stringResource(R.string.content_validity_max_days),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                presets.forEach { days ->
                    FilterChip(
                        selected = validityDays == days,
                        onClick = { onValidityDaysChange(days) },
                        label = { Text(stringResource(R.string.content_validity_days_format, days)) },
                    )
                }
            }
            Button(
                onClick = onConfirm,
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(stringResource(R.string.content_validity_confirm))
            }
            Spacer(modifier = Modifier.height(16.dp))
        }
    }
}

@Composable
fun VaultCaptureFlow(
    validityDays: Int,
    onValidityDaysChange: (Int) -> Unit,
    showValiditySheet: Boolean,
    showAudioRecorder: Boolean,
    errorMessage: String?,
    onConfirmValidity: () -> Unit,
    onDismissValidity: () -> Unit,
    onDismissAudio: () -> Unit,
    onAudioSaved: (java.io.File) -> Unit,
    onDismissError: () -> Unit,
) {
    if (showValiditySheet) {
        ContentValiditySheet(
            validityDays = validityDays,
            onValidityDaysChange = onValidityDaysChange,
            onConfirm = onConfirmValidity,
            onDismiss = onDismissValidity,
        )
    }

    if (showAudioRecorder) {
        Dialog(
            onDismissRequest = onDismissAudio,
            properties = DialogProperties(usePlatformDefaultWidth = false),
        ) {
            Surface(modifier = Modifier.fillMaxSize()) {
                AudioRecordingSheet(
                    onSave = onAudioSaved,
                    onDismiss = onDismissAudio,
                )
            }
        }
    }

    errorMessage?.let { message ->
        AlertDialog(
            onDismissRequest = onDismissError,
            title = { Text(stringResource(R.string.common_error)) },
            text = { Text(message) },
            confirmButton = {
                TextButton(onClick = onDismissError) {
                    Text(stringResource(R.string.common_ok))
                }
            },
        )
    }
}

fun hasCameraPermission(context: android.content.Context): Boolean =
    ContextCompat.checkSelfPermission(context, android.Manifest.permission.CAMERA) ==
        PackageManager.PERMISSION_GRANTED

fun hasMicrophonePermission(context: android.content.Context): Boolean =
    ContextCompat.checkSelfPermission(context, android.Manifest.permission.RECORD_AUDIO) ==
        PackageManager.PERMISSION_GRANTED
