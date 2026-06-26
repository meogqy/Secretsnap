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

package com.secretsnap.app.gallery.albums.detail.ui

import android.content.res.Resources
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.assisted.Assisted
import dagger.assisted.AssistedFactory
import dagger.assisted.AssistedInject
import dagger.hilt.android.lifecycle.HiltViewModel
import com.secretsnap.app.R
import com.secretsnap.app.gallery.albums.detail.ui.AlbumDetailNavigator.NavigationEvent.ShowToast
import com.secretsnap.app.gallery.albums.domain.AlbumRepository
import com.secretsnap.app.gallery.albums.domain.model.Album
import com.secretsnap.app.gallery.components.PhotoTile
import com.secretsnap.app.gallery.duplicate.DuplicatePhotoService
import com.secretsnap.app.gallery.duplicate.DuplicateReviewGroup
import com.secretsnap.app.gallery.duplicate.DuplicateScanMode
import com.secretsnap.app.gallery.duplicate.DuplicateScanUiState
import com.secretsnap.app.gallery.ui.navigation.PhotoAction
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.repositories.PhotoRepository
import com.secretsnap.app.gallery.ui.navigation.PhotoAction.DeletePhotos
import com.secretsnap.app.gallery.ui.navigation.PhotoAction.OpenPhoto
import com.secretsnap.app.sort.domain.SortConfig
import com.secretsnap.app.sort.domain.SortRepository
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.receiveAsFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

const val ALBUM_DETAIL_UUID = "album_uuid"

@HiltViewModel(assistedFactory = AlbumDetailViewModel.Factory::class)
class AlbumDetailViewModel @AssistedInject constructor(
    @Assisted(ALBUM_DETAIL_UUID) private val albumUUID: String,
    private val albumsRepository: AlbumRepository,
    private val sortRepository: SortRepository,
    private val resources: Resources,
    private val duplicatePhotoService: DuplicatePhotoService,
    private val photoRepository: PhotoRepository,
) : ViewModel() {

    private val duplicateScanStateFlow = MutableStateFlow<DuplicateScanUiState>(DuplicateScanUiState.Hidden)
    val duplicateScanState = duplicateScanStateFlow.asStateFlow()

    private val duplicateDeleteConfirmFlow = MutableStateFlow(false)
    val duplicateDeleteConfirm = duplicateDeleteConfirmFlow.asStateFlow()

    private val sortFlow = sortRepository.observeSortFor(albumUuid = albumUUID, default = SortConfig.Album.default)

    @OptIn(ExperimentalCoroutinesApi::class)
    private val albumFlow = sortFlow.flatMapLatest { sort ->
        albumsRepository.observeAlbumWithPhotos(albumUUID, sort)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(), Album.Placeholder)

    private val pinnedPhotoIdsFlow = albumsRepository.observePinnedPhotoUUIDs(albumUUID)
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(), emptySet())

    private val photoActionsChannel = Channel<PhotoAction>()
    val photoActions = photoActionsChannel.receiveAsFlow()

    val uiState = combine(
        albumFlow,
        sortFlow,
        pinnedPhotoIdsFlow,
    ) { album, sort, pinnedIds ->
        AlbumDetailUiState(
            albumId = album.uuid,
            albumName = album.name,
            photos = album.files.map {
                PhotoTile(
                    it.internalThumbnailFileName,
                    it.type,
                    it.uuid,
                    pinned = it.uuid in pinnedIds,
                )
            },
            sort = sort,
            pinnedPhotoIds = pinnedIds,
        )
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(), AlbumDetailUiState())


    private val navEventsChannel = Channel<AlbumDetailNavigator.NavigationEvent>()
    val navEvents = navEventsChannel.receiveAsFlow()

    fun handleUiEvent(event: AlbumDetailUiEvent) {
        when (event) {
            is AlbumDetailUiEvent.OnDelete -> {
                val photos = albumFlow.value.files.filter { event.items.contains(it.uuid) }
                photoActionsChannel.trySend(DeletePhotos(photos))
            }

            is AlbumDetailUiEvent.OpenPhoto -> {
                photoActionsChannel.trySend(
                    OpenPhoto(
                        event.item.uuid,
                        albumFlow.value.uuid
                    )
                )
            }

            AlbumDetailUiEvent.DeleteAlbum -> {
                viewModelScope.launch {
                    albumsRepository.deleteAlbum(albumFlow.value)
                        .onSuccess {
                            navEventsChannel.trySend(
                                ShowToast(
                                    resources.getString(R.string.gallery_albums_deleted)
                                )
                            )
                            navEventsChannel.trySend(AlbumDetailNavigator.NavigationEvent.Close)
                        }
                        .onFailure {
                            navEventsChannel.trySend(
                                ShowToast(
                                    resources.getString(R.string.common_error)
                                )
                            )
                        }
                }
            }

            is AlbumDetailUiEvent.RemoveFromAlbum -> {
                viewModelScope.launch {
                    albumsRepository.unlink(event.items, albumFlow.value.uuid)
                    navEventsChannel.trySend(
                        ShowToast(
                            resources.getString(R.string.common_ok)
                        )
                    )
                }
            }

            is AlbumDetailUiEvent.RenameAlbum -> renameAlbum(event.newName)
            is AlbumDetailUiEvent.SortChanged -> viewModelScope.launch {
                sortRepository.updateSortFor(albumUuid = albumUUID, sort = event.sort)
            }
            is AlbumDetailUiEvent.SetPinned -> viewModelScope.launch {
                albumsRepository.setPinned(event.items, albumFlow.value.uuid, event.pinned)
            }
        }
    }

    private fun renameAlbum(newName: String) {
        viewModelScope.launch(Dispatchers.IO) {
            albumsRepository.rename(
                albumUUID = albumFlow.value.uuid,
                newName = newName,
            )
        }
    }

    fun openDuplicateScanOptions(mode: DuplicateScanMode) {
        duplicateScanStateFlow.value = DuplicateScanUiState.Options(mode)
    }

    fun dismissDuplicateScan() {
        duplicateScanStateFlow.value = DuplicateScanUiState.Hidden
        duplicateDeleteConfirmFlow.value = false
    }

    fun startDuplicateScan() {
        val state = duplicateScanStateFlow.value
        if (state !is DuplicateScanUiState.Options) return
        val mode = state.mode
        val photos = albumFlow.value.files
        if (photos.size <= 1) {
            navEventsChannel.trySend(
                ShowToast(
                    resources.getString(
                        R.string.duplicate_scan_empty,
                        resources.getString(mode.emptyHintRes),
                    ),
                ),
            )
            dismissDuplicateScan()
            return
        }

        viewModelScope.launch {
            duplicateScanStateFlow.value = DuplicateScanUiState.Scanning(mode, 0.05f, "")
            val groups = withContext(Dispatchers.IO) {
                when (mode) {
                    DuplicateScanMode.EXACT -> duplicatePhotoService.findExactDuplicates(photos) { progress, status ->
                        duplicateScanStateFlow.value = DuplicateScanUiState.Scanning(
                            mode,
                            progress.coerceAtLeast(0.05f),
                            status,
                        )
                    }
                    DuplicateScanMode.SIMILAR -> duplicatePhotoService.findSimilarPhotos(photos) { progress, status ->
                        duplicateScanStateFlow.value = DuplicateScanUiState.Scanning(
                            mode,
                            progress.coerceAtLeast(0.05f),
                            status,
                        )
                    }
                }
            }

            if (groups.isEmpty()) {
                navEventsChannel.trySend(
                    ShowToast(
                        resources.getString(
                            R.string.duplicate_scan_empty,
                            resources.getString(mode.emptyHintRes),
                        ),
                    ),
                )
                dismissDuplicateScan()
            } else {
                duplicateScanStateFlow.value = DuplicateScanUiState.Review(
                    mode = mode,
                    groups = groups.map { DuplicateReviewGroup.from(it) },
                )
            }
        }
    }

    fun toggleDuplicateSelection(groupIndex: Int, photo: Photo) {
        val state = duplicateScanStateFlow.value
        if (state !is DuplicateScanUiState.Review) return
        val groups = state.groups.toMutableList()
        if (groupIndex !in groups.indices) return
        groups[groupIndex] = groups[groupIndex].toggleDeletion(photo)
        duplicateScanStateFlow.value = state.copy(groups = groups)
    }

    fun selectAllDuplicateDeletions() {
        val state = duplicateScanStateFlow.value
        if (state !is DuplicateScanUiState.Review) return
        duplicateScanStateFlow.value = state.copy(
            groups = state.groups.map { it.selectAllDuplicatesForDeletion() },
        )
    }

    fun selectedDuplicateCount(): Int {
        val state = duplicateScanStateFlow.value
        if (state !is DuplicateScanUiState.Review) return 0
        return state.groups.sumOf { it.selectedForDeletion.size }
    }

    fun requestDuplicateDelete() {
        if (selectedDuplicateCount() > 0) {
            duplicateDeleteConfirmFlow.value = true
        }
    }

    fun dismissDuplicateDeleteConfirm() {
        duplicateDeleteConfirmFlow.value = false
    }

    fun confirmDuplicateDelete() {
        val state = duplicateScanStateFlow.value
        if (state !is DuplicateScanUiState.Review) return
        val toDelete = state.groups.flatMap { group ->
            group.items.filter { group.selectedForDeletion.contains(it.uuid) }
        }
        duplicateDeleteConfirmFlow.value = false
        viewModelScope.launch {
            var deleted = 0
            withContext(Dispatchers.IO) {
                toDelete.forEach { photo ->
                    if (photoRepository.safeDeletePhoto(photo)) deleted++
                }
            }
            navEventsChannel.trySend(
                ShowToast(
                    if (deleted > 0) {
                        resources.getString(
                            R.string.duplicate_scan_delete_success,
                            deleted,
                            resources.getString(state.mode.resultHintRes),
                        )
                    } else {
                        resources.getString(R.string.common_error)
                    },
                ),
            )
            dismissDuplicateScan()
        }
    }

    @AssistedFactory
    interface Factory {
        fun create(@Assisted(ALBUM_DETAIL_UUID) albumUUID: String): AlbumDetailViewModel
    }
}
