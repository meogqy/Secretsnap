/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.ui

import com.secretsnap.app.sort.domain.Sort
import com.secretsnap.app.gallery.components.PhotoTile

sealed interface GalleryUiEvent {
    data class OpenPhoto(val item: PhotoTile) : GalleryUiEvent
    data class OnDelete(val items: List<String>) : GalleryUiEvent
    data object OnAddToAlbum : GalleryUiEvent
    data object CancelAlbumSelection : GalleryUiEvent
    data class SortChanged(val sort: Sort) : GalleryUiEvent
    data class MediaFilterChanged(val filter: GalleryMediaFilter) : GalleryUiEvent
}
