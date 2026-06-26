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

package com.secretsnap.app.gallery.albums.detail.ui.compose

import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBars
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LargeTopAppBar
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.navigation.NavController
import com.secretsnap.app.R
import com.secretsnap.app.gallery.albums.detail.ui.AlbumDetailUiEvent
import com.secretsnap.app.gallery.albums.detail.ui.AlbumDetailViewModel
import com.secretsnap.app.gallery.duplicate.DuplicateScanMode
import com.secretsnap.app.gallery.duplicate.DuplicateScanOptionsSheet
import com.secretsnap.app.gallery.duplicate.DuplicateScanProgressSheet
import com.secretsnap.app.gallery.duplicate.DuplicateScanUiState
import com.secretsnap.app.gallery.duplicate.DuplicateReviewSheet
import com.secretsnap.app.gallery.albums.ui.compose.RenameAlbumDialog
import com.secretsnap.app.sort.domain.SortConfig
import com.secretsnap.app.sort.ui.SortingMenu
import com.secretsnap.app.sort.ui.SortingMenuIconButton
import com.secretsnap.app.ui.components.ConfirmationDialog
import com.secretsnap.app.ui.components.RoundedDropdownMenu
import com.secretsnap.app.ui.theme.AppTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AlbumDetailScreen(viewModel: AlbumDetailViewModel, navController: NavController) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val duplicateScanState by viewModel.duplicateScanState.collectAsStateWithLifecycle()
    val duplicateDeleteConfirm by viewModel.duplicateDeleteConfirm.collectAsStateWithLifecycle()
    val selectedDuplicateCount = when (val scanState = duplicateScanState) {
        is DuplicateScanUiState.Review -> scanState.groups.sumOf { it.selectedForDeletion.size }
        else -> 0
    }
    val scrollBehavior = TopAppBarDefaults.exitUntilCollapsedScrollBehavior()

    var showConfirmDeleteDialog by remember { mutableStateOf(false) }
    var showRenameDialog by remember { mutableStateOf(false) }

    AppTheme {
        Scaffold(
            topBar = {
                var showMore by remember { mutableStateOf(false) }

                LargeTopAppBar(
                    title = { Text(uiState.albumName) },
                    navigationIcon = {
                        IconButton(
                            onClick = { navController.navigateUp() }
                        ) {
                            Icon(
                                painter = painterResource(R.drawable.ic_back),
                                contentDescription = stringResource(R.string.process_close)
                            )
                        }
                    },
                    windowInsets = WindowInsets.statusBars,
                    scrollBehavior = scrollBehavior,
                    actions = {
                        var showSortMenu by remember { mutableStateOf(false) }

                        SortingMenuIconButton(
                            config = SortConfig.Album,
                            sort = uiState.sort,
                            onClick = { showSortMenu = true }
                        )

                        SortingMenu(
                            config = SortConfig.Album,
                            expanded = showSortMenu,
                            onDismissRequest = {showSortMenu = false },
                            sort = uiState.sort,
                            onSortChanged = { viewModel.handleUiEvent(AlbumDetailUiEvent.SortChanged(it)) },
                        )

                        IconButton(onClick = { showMore = true }) {
                            Icon(
                                painter = painterResource(R.drawable.ic_more),
                                contentDescription = stringResource(R.string.common_more)
                            )
                        }

                        RoundedDropdownMenu(
                            expanded = showMore,
                            onDismissRequest = { showMore = false },
                            modifier = Modifier.animateContentSize()
                        ) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.common_delete)) },
                                onClick = {
                                    showMore = false
                                    showConfirmDeleteDialog = true
                                },
                                leadingIcon = {
                                    Icon(
                                        painter = painterResource(R.drawable.ic_delete),
                                        contentDescription = stringResource(R.string.common_delete)
                                    )
                                }
                            )

                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.common_rename)) },
                                onClick = {
                                    showMore = false
                                    showRenameDialog = true
                                },
                                leadingIcon = {
                                    Icon(
                                        painter = painterResource(R.drawable.ic_edit),
                                        contentDescription = stringResource(R.string.common_rename),
                                    )
                                }
                            )

                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.duplicate_scan_exact_menu)) },
                                onClick = {
                                    showMore = false
                                    viewModel.openDuplicateScanOptions(DuplicateScanMode.EXACT)
                                },
                                leadingIcon = {
                                    Icon(
                                        painter = painterResource(R.drawable.ic_image),
                                        contentDescription = null,
                                    )
                                }
                            )

                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.duplicate_scan_similar_menu)) },
                                onClick = {
                                    showMore = false
                                    viewModel.openDuplicateScanOptions(DuplicateScanMode.SIMILAR)
                                },
                                leadingIcon = {
                                    Icon(
                                        painter = painterResource(R.drawable.ic_image),
                                        contentDescription = null,
                                    )
                                }
                            )
                        }
                    }
                )
            }
        ) { contentPadding ->
            AlbumDetailContent(
                uiState = uiState,
                handleUiEvent = { viewModel.handleUiEvent(it) },
                modifier = Modifier
                    .padding(top = contentPadding.calculateTopPadding())
                    .nestedScroll(scrollBehavior.nestedScrollConnection),
            )

            ConfirmationDialog(
                show = showConfirmDeleteDialog,
                onDismissRequest = { showConfirmDeleteDialog = false },
                text = stringResource(R.string.common_are_you_sure),
                onConfirm = { viewModel.handleUiEvent(AlbumDetailUiEvent.DeleteAlbum) }
            )

            ConfirmationDialog(
                show = duplicateDeleteConfirm,
                onDismissRequest = { viewModel.dismissDuplicateDeleteConfirm() },
                text = stringResource(R.string.duplicate_review_delete_confirm, selectedDuplicateCount),
                confirmText = stringResource(R.string.common_delete),
                dismissText = stringResource(R.string.common_cancel),
                onConfirm = { viewModel.confirmDuplicateDelete() },
            )

            RenameAlbumDialog(
                show = showRenameDialog,
                onDismiss = { showRenameDialog = false },
                currentName = uiState.albumName,
                onRename = { newName ->
                    viewModel.handleUiEvent(AlbumDetailUiEvent.RenameAlbum(newName))
                }
            )

            when (val scanState = duplicateScanState) {
                is DuplicateScanUiState.Options -> {
                    DuplicateScanOptionsSheet(
                        mode = scanState.mode,
                        visible = true,
                        onDismissRequest = { viewModel.dismissDuplicateScan() },
                        onSearch = { viewModel.startDuplicateScan() },
                    )
                }
                is DuplicateScanUiState.Scanning -> {
                    DuplicateScanProgressSheet(
                        state = scanState,
                        visible = true,
                        onDismissRequest = {},
                    )
                }
                is DuplicateScanUiState.Review -> {
                    DuplicateReviewSheet(
                        state = scanState,
                        visible = true,
                        onDismissRequest = { viewModel.dismissDuplicateScan() },
                        onToggleSelection = { index, photo ->
                            viewModel.toggleDuplicateSelection(index, photo)
                        },
                        onSelectAllDuplicates = { viewModel.selectAllDuplicateDeletions() },
                        onDeleteSelected = { viewModel.requestDuplicateDelete() },
                        selectedCount = selectedDuplicateCount,
                    )
                }
                DuplicateScanUiState.Hidden -> Unit
            }
        }
    }
}
