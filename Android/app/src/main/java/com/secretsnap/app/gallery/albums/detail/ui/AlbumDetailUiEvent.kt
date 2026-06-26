/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.albums.detail.ui

import com.secretsnap.app.sort.domain.Sort
import com.secretsnap.app.gallery.components.PhotoTile

sealed interface AlbumDetailUiEvent {
    data class OpenPhoto(val item: PhotoTile) : AlbumDetailUiEvent
    data class OnDelete(val items: List<String>) : AlbumDetailUiEvent
    data class RemoveFromAlbum(val items: List<String>) : AlbumDetailUiEvent
    data object DeleteAlbum : AlbumDetailUiEvent
    data class RenameAlbum(val newName: String) : AlbumDetailUiEvent
    data class SortChanged(val sort: Sort) : AlbumDetailUiEvent
    data class SetPinned(val items: List<String>, val pinned: Boolean) : AlbumDetailUiEvent
}
