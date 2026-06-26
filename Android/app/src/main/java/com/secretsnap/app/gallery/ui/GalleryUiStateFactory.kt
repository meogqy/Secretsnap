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

package com.secretsnap.app.gallery.ui

import com.secretsnap.app.sort.domain.Sort
import android.net.Uri
import com.secretsnap.app.gallery.components.PhotoTile
import com.secretsnap.app.model.database.entity.Photo
import javax.inject.Inject

class GalleryUiStateFactory @Inject constructor() {
    fun create(
        allPhotos: List<Photo>,
        filteredPhotos: List<Photo>,
        showAlbumSelectionDialog: Boolean,
        sort: Sort,
        mediaFilter: GalleryMediaFilter,
    ): GalleryUiState {
        return if (allPhotos.isEmpty()) {
            GalleryUiState.Empty
        } else {
            GalleryUiState.Content(
                photos = filteredPhotos.map {
                    PhotoTile(
                        fileName = it.fileName,
                        type = it.type,
                        uuid = it.uuid
                    )
                },
                showAlbumSelectionDialog = showAlbumSelectionDialog,
                sort = sort,
                mediaFilter = mediaFilter,
            )
        }
    }
}