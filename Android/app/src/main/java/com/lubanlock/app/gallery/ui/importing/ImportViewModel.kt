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

package com.lubanlock.app.gallery.ui.importing

import android.app.Application
import android.net.Uri
import dagger.hilt.android.lifecycle.HiltViewModel
import com.lubanlock.app.gallery.albums.domain.AlbumRepository
import com.lubanlock.app.model.repositories.ImportSource
import com.lubanlock.app.model.repositories.PhotoRepository
import com.lubanlock.app.uicomponnets.base.processdialogs.BaseProcessViewModel
import javax.inject.Inject

/**
 * View model to handle importing photos.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
@HiltViewModel
class ImportViewModel @Inject constructor(
    app: Application,
    private val photoRepository: PhotoRepository,
    private val albumRepository: AlbumRepository,
    private val sharedUrisStore: SharedUrisStore,
) : BaseProcessViewModel<Uri>(app) {

    var albumUUID: String? = null
    var importSource = ImportSource.InApp

    /** Counters used to compose the post-import user feedback. */
    var importedCount: Int = 0
        private set
    var originalDeletedCount: Int = 0
        private set
    var originalDeleteFailedCount: Int = 0
        private set

    override suspend fun processItem(item: Uri) {
        val result = photoRepository.importPhotoAndMaybeDeleteOriginal(
            sourceUri = item,
            importSource = importSource,
        )
        when (result) {
            is PhotoRepository.ImportResult.Failure -> {
                failuresOccurred = true
                return
            }
            is PhotoRepository.ImportResult.Success -> {
                importedCount++
                if (result.originalDeleted) originalDeletedCount++
                else if (result.deleteAttempted) originalDeleteFailedCount++
            }
        }

        albumUUID?.let {
            albumRepository.link(listOf(result.photoUUID), it)
        }
    }

    override suspend fun postProcess() {
        super.postProcess()

        sharedUrisStore.reset()
    }
}