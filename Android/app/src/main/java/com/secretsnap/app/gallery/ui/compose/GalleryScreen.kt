/*
 *   Copyright 2020–2026 Leon Latsch
 *
 *   Licensed under the Apache License, Version 2.0 (the "License");
 *   you may not use this file except in compliance with the License.
 *   You may obtain a copy of the License at
 *
 *        http://www.apache.org/licenses/LICENSE-2.0
 *
 *   Unless required by applicable law or agreed to in writing, software
 *   distributed under the License is distributed on an "AS IS" BASIS,
 *   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *   See the License for the specific language governing permissions and
 *   limitations under the License.
 */

package com.secretsnap.app.gallery.ui.compose

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBars
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.CompareArrows
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LargeTopAppBar
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import android.Manifest
import com.secretsnap.app.R
import com.secretsnap.app.capture.VaultCaptureKind
import com.secretsnap.app.capture.ui.QuickCaptureMenu
import com.secretsnap.app.capture.ui.VaultCaptureFlow
import com.secretsnap.app.capture.ui.VaultCaptureLaunchers
import com.secretsnap.app.capture.ui.hasCameraPermission
import com.secretsnap.app.capture.ui.hasMicrophonePermission
import com.secretsnap.app.gallery.components.AlbumPickerDialog
import com.secretsnap.app.gallery.components.rememberMultiSelectionState
import com.secretsnap.app.gallery.ui.GalleryUiEvent
import com.secretsnap.app.gallery.ui.GalleryUiState
import com.secretsnap.app.gallery.ui.GalleryViewModel
import com.secretsnap.app.news.newfeatures.ui.NewFeaturesSheet
import com.secretsnap.app.other.IntentGuards
import com.secretsnap.app.security.permissions.AppPermissions
import com.secretsnap.app.security.permissions.PermissionGuard
import com.secretsnap.app.settings.ui.compose.LocalConfig
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.sort.domain.SortConfig
import com.secretsnap.app.sort.ui.SortingMenu
import com.secretsnap.app.sort.ui.SortingMenuIconButton
import com.secretsnap.app.telemetry.ui.TelemetryOptInQuestionSheet
import com.secretsnap.app.ui.components.AppName
import com.secretsnap.app.ui.theme.AppTheme
import java.io.File

private fun Context.findActivity(): Activity? {
    var ctx: Context? = this
    while (ctx is ContextWrapper) {
        if (ctx is Activity) return ctx
        ctx = ctx.baseContext
    }
    return null
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun GalleryScreen(
    viewModel: GalleryViewModel,
    onPrivateTransfer: () -> Unit = {},
    initialValidityDays: Int = 7,
    captureLaunchers: VaultCaptureLaunchers,
    onIngestCapture: (File, VaultCaptureKind, Int) -> Unit,
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val appConfig = LocalConfig.current

    var validityDays by remember { mutableIntStateOf(initialValidityDays) }
    var showValiditySheet by remember { mutableStateOf(false) }
    var pendingKind by remember { mutableStateOf<VaultCaptureKind?>(null) }
    var showAudioRecorder by remember { mutableStateOf(false) }
    var captureError by remember { mutableStateOf<String?>(null) }

    val cameraPermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        val kind = pendingKind
        pendingKind = null
        if (granted && kind != null) {
            when (kind) {
                VaultCaptureKind.PHOTO -> captureLaunchers.onLaunchPhoto()
                VaultCaptureKind.VIDEO -> captureLaunchers.onLaunchVideo()
                VaultCaptureKind.AUDIO -> Unit
            }
        } else if (!granted) {
            captureError = context.getString(R.string.capture_camera_permission_required)
            // Permanent denial: MIUI / HarmonyOS / ColorOS will no longer
            // show the dialog after two declines. Send the user to settings.
            val activity = context.findActivity()
            if (activity != null &&
                PermissionGuard.shouldOpenSettings(activity, AppPermissions.camera)
            ) {
                runCatching {
                    activity.startActivity(
                        IntentGuards.appSettingsIntent(context),
                    )
                }
            }
        }
    }

    val microphonePermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        if (granted) {
            showAudioRecorder = true
        } else {
            captureError = context.getString(R.string.capture_microphone_permission_required)
            // Same permanent-denial handling as the camera permission.
            val activity = context.findActivity()
            if (activity != null &&
                PermissionGuard.shouldOpenSettings(activity, AppPermissions.microphone)
            ) {
                runCatching {
                    activity.startActivity(IntentGuards.appSettingsIntent(context))
                }
            }
        }
    }

    fun beginCapture(kind: VaultCaptureKind) {
        pendingKind = kind
        showValiditySheet = true
    }

    fun confirmValidity() {
        val kind = pendingKind ?: return
        showValiditySheet = false
        when (kind) {
            VaultCaptureKind.PHOTO, VaultCaptureKind.VIDEO -> {
                if (!hasCameraPermission(context)) {
                    pendingKind = kind
                    // Skip the launcher if the OS will silently decline
                    // (permanent denial on MIUI / HarmonyOS).
                    val activity = context.findActivity()
                    if (activity != null &&
                        PermissionGuard.shouldOpenSettings(activity, AppPermissions.camera)
                    ) {
                        runCatching {
                            activity.startActivity(IntentGuards.appSettingsIntent(context))
                        }
                        return
                    }
                    cameraPermissionLauncher.launch(AppPermissions.camera)
                    return
                }
                when (kind) {
                    VaultCaptureKind.PHOTO -> captureLaunchers.onLaunchPhoto()
                    VaultCaptureKind.VIDEO -> captureLaunchers.onLaunchVideo()
                    VaultCaptureKind.AUDIO -> Unit
                }
            }
            VaultCaptureKind.AUDIO -> {
                if (!hasMicrophonePermission(context)) {
                    val activity = context.findActivity()
                    if (activity != null &&
                        PermissionGuard.shouldOpenSettings(activity, AppPermissions.microphone)
                    ) {
                        runCatching {
                            activity.startActivity(IntentGuards.appSettingsIntent(context))
                        }
                        return
                    }
                    microphonePermissionLauncher.launch(AppPermissions.microphone)
                    return
                }
                showAudioRecorder = true
            }
        }
        pendingKind = null
    }

    val scrollBehavior = TopAppBarDefaults.exitUntilCollapsedScrollBehavior()

    AppTheme {
        Scaffold(
            topBar = {
                LargeTopAppBar(
                    title = { AppName(color = MaterialTheme.colorScheme.primary) },
                    windowInsets = WindowInsets.statusBars,
                    scrollBehavior = scrollBehavior,
                    navigationIcon = {
                        QuickCaptureMenu(
                            onPhoto = { beginCapture(VaultCaptureKind.PHOTO) },
                            onVideo = { beginCapture(VaultCaptureKind.VIDEO) },
                            onAudio = { beginCapture(VaultCaptureKind.AUDIO) },
                        )
                    },
                    actions = {
                        IconButton(
                            onClick = onPrivateTransfer,
                            modifier = Modifier.testTag("gallery.privateTransfer"),
                        ) {
                            Icon(
                                imageVector = Icons.AutoMirrored.Filled.CompareArrows,
                                contentDescription = stringResource(R.string.private_transfer_toolbar),
                            )
                        }
                        if (uiState is GalleryUiState.Content) {
                            val sort = (uiState as GalleryUiState.Content).sort

                            var showSortMenu by remember { mutableStateOf(false) }

                            SortingMenuIconButton(
                                config = SortConfig.Gallery,
                                sort = sort,
                                onClick = { showSortMenu = true },
                            )

                            SortingMenu(
                                config = SortConfig.Gallery,
                                expanded = showSortMenu,
                                onDismissRequest = { showSortMenu = false },
                                sort = sort,
                                onSortChanged = { sort ->
                                    viewModel.handleUiEvent(GalleryUiEvent.SortChanged(sort))
                                }
                            )
                        }
                    }
                )
            },
            modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection)
        ) { contentPadding ->
            val modifier = Modifier.padding(top = contentPadding.calculateTopPadding())

            when (uiState) {
                is GalleryUiState.Empty -> GalleryPlaceholder(
                    modifier = modifier,
                )

                is GalleryUiState.Content -> {
                    val contentUiState = uiState as GalleryUiState.Content
                    val multiSelectionState = rememberMultiSelectionState(
                        items = contentUiState.photos.map { it.uuid }
                    )

                    Column(modifier = modifier.fillMaxSize()) {
                        GalleryMediaFilterBar(
                            selected = contentUiState.mediaFilter,
                            onFilterSelected = {
                                viewModel.handleUiEvent(GalleryUiEvent.MediaFilterChanged(it))
                            },
                        )
                        GalleryContent(
                            uiState = contentUiState,
                            handleUiEvent = { viewModel.handleUiEvent(it) },
                            multiSelectionState = multiSelectionState,
                            modifier = Modifier.fillMaxSize(),
                        )
                    }

                    AlbumPickerDialog(
                        visible = contentUiState.showAlbumSelectionDialog,
                        selectedItemIds = multiSelectionState.selectedItems.value.toList(),
                        onAlbumSelected = { multiSelectionState.cancelSelection() },
                        onDismissRequest = { viewModel.handleUiEvent(GalleryUiEvent.CancelAlbumSelection) }
                    )
                }
            }
        }

        NewFeaturesSheet()
        TelemetryOptInQuestionSheet()

        VaultCaptureFlow(
            validityDays = validityDays,
            onValidityDaysChange = { days ->
                validityDays = Config.clampCaptureValidityDays(days)
                appConfig?.captureValidityDays = validityDays
            },
            showValiditySheet = showValiditySheet,
            showAudioRecorder = showAudioRecorder,
            errorMessage = captureError,
            onConfirmValidity = { confirmValidity() },
            onDismissValidity = {
                showValiditySheet = false
                pendingKind = null
            },
            onDismissAudio = { showAudioRecorder = false },
            onAudioSaved = { file ->
                showAudioRecorder = false
                onIngestCapture(file, VaultCaptureKind.AUDIO, validityDays)
            },
            onDismissError = { captureError = null },
        )
    }
}
