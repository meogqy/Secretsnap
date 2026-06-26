/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.albums.detail.ui.compose

import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.tooling.preview.Preview
import com.secretsnap.app.R
import com.secretsnap.app.gallery.albums.detail.ui.AlbumDetailUiEvent
import com.secretsnap.app.gallery.albums.detail.ui.AlbumDetailUiState
import com.secretsnap.app.gallery.components.AlbumPickerDialog
import com.secretsnap.app.gallery.components.PhotoGallery
import com.secretsnap.app.gallery.components.PhotoTile
import com.secretsnap.app.gallery.components.rememberMultiSelectionState
import com.secretsnap.app.model.database.entity.PhotoType
import com.secretsnap.app.ui.theme.AppTheme

@Composable
fun AlbumDetailContent(
    uiState: AlbumDetailUiState,
    handleUiEvent: (AlbumDetailUiEvent) -> Unit,
    modifier: Modifier = Modifier,
) {
    val multiSelectionState =
        rememberMultiSelectionState(items = uiState.photos.map { it.uuid })

    var showAlbumSelection by rememberSaveable(multiSelectionState.selectedItems.value) {
        mutableStateOf(false)
    }

    PhotoGallery(
        photos = uiState.photos,
        albumName = uiState.albumName,
        multiSelectionState = multiSelectionState,
        onOpenPhoto = { handleUiEvent(AlbumDetailUiEvent.OpenPhoto(it)) },
        onDelete = {
            handleUiEvent(
                AlbumDetailUiEvent.OnDelete(
                    multiSelectionState.selectedItems.value.toList()
                )
            )
        },
        additionalMultiSelectionActions = {
            val selectedIds = multiSelectionState.selectedItems.value.toList()
            val anyPinned = selectedIds.any { it in uiState.pinnedPhotoIds }
            val anyUnpinned = selectedIds.any { it !in uiState.pinnedPhotoIds }

            HorizontalDivider()
            DropdownMenuItem(
                text = { Text(stringResource(R.string.menu_ms_remove_from_album)) },
                onClick = {
                    handleUiEvent(AlbumDetailUiEvent.RemoveFromAlbum(selectedIds))
                    multiSelectionState.dismissMore()
                    multiSelectionState.cancelSelection()
                },
                leadingIcon = {
                    Icon(
                        painterResource(R.drawable.ic_close),
                        contentDescription = stringResource(R.string.menu_ms_remove_from_album),
                    )
                }
            )
            DropdownMenuItem(
                leadingIcon = {
                    Icon(
                        painter = painterResource(R.drawable.ic_folder),
                        contentDescription = null
                    )
                },
                text = { Text(stringResource(R.string.menu_ms_add_to_album)) },
                onClick = {
                    showAlbumSelection = true
                    multiSelectionState.dismissMore()
                },
            )
            if (anyUnpinned) {
                DropdownMenuItem(
                    leadingIcon = {
                        Icon(
                            painter = painterResource(R.drawable.ic_pin),
                            contentDescription = null,
                        )
                    },
                    text = { Text(stringResource(R.string.menu_ms_pin)) },
                    onClick = {
                        handleUiEvent(AlbumDetailUiEvent.SetPinned(selectedIds, pinned = true))
                        multiSelectionState.dismissMore()
                        multiSelectionState.cancelSelection()
                    },
                )
            }
            if (anyPinned) {
                DropdownMenuItem(
                    leadingIcon = {
                        Icon(
                            painter = painterResource(R.drawable.ic_pin_off),
                            contentDescription = null,
                        )
                    },
                    text = { Text(stringResource(R.string.menu_ms_unpin)) },
                    onClick = {
                        handleUiEvent(AlbumDetailUiEvent.SetPinned(selectedIds, pinned = false))
                        multiSelectionState.dismissMore()
                        multiSelectionState.cancelSelection()
                    },
                )
            }
        },
        modifier = modifier,
    )

    AlbumPickerDialog(
        visible = showAlbumSelection,
        selectedItemIds = multiSelectionState.selectedItems.value.toList(),
        onAlbumSelected = { multiSelectionState.cancelSelection() },
        onDismissRequest = { showAlbumSelection = false }
    )
}

@Preview(showBackground = true, showSystemUi = true)
@Composable
private fun AlbumsDetailScreenPreview() {
    AppTheme {
        AlbumDetailContent(
            uiState = AlbumDetailUiState(
                "",
                "Album Name",
                listOf(
                    PhotoTile("file1", PhotoType.JPEG, "uuid1"),
                    PhotoTile("file2", PhotoType.JPEG, "uuid2"),
                )
            ),
            handleUiEvent = {},
        )
    }
}
