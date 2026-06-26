/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.imageviewer.ui

import android.app.Application
import androidx.annotation.OptIn
import androidx.lifecycle.viewModelScope
import androidx.media3.common.MediaItem
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DataSource
import androidx.media3.exoplayer.source.MediaSource
import androidx.media3.exoplayer.source.ProgressiveMediaSource
import dagger.assisted.Assisted
import dagger.assisted.AssistedFactory
import dagger.assisted.AssistedInject
import dagger.hilt.android.lifecycle.HiltViewModel
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.gallery.albums.domain.AlbumRepository
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.repositories.PhotoRepository
import com.secretsnap.app.security.BurnAfterReadingService
import com.secretsnap.app.security.BurnPolicy
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.sort.domain.SortConfig
import com.secretsnap.app.sort.domain.SortRepository
import com.secretsnap.app.transcoding.data.AesCbcRandomAccessDataSource
import com.secretsnap.app.uicomponnets.bindings.ObservableViewModel
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import android.net.Uri

sealed interface ImageViewerUiEvent {
    data class ConfirmDelete(val item: ImageViewerItem) : ImageViewerUiEvent
    data class SetPinned(
        val photoUuid: String,
        val pinned: Boolean,
    ) : ImageViewerUiEvent
    data class UpdateLoopVideos(val newValue: Boolean) : ImageViewerUiEvent
    data class UpdateVideoPlaybackSpeed(val newValue: Float) : ImageViewerUiEvent
    data class UpdateShowControls(val newValue: Boolean) : ImageViewerUiEvent
    data object ToggleShowControls : ImageViewerUiEvent
    data object ToggleMuteVideoPlayer : ImageViewerUiEvent
    data class UpdateCurrentDialog(val newValue: ImageViewerUiState.Dialog?) : ImageViewerUiEvent
    data class ApplyBurnPolicy(val item: ImageViewerItem, val policy: BurnPolicy) : ImageViewerUiEvent
    data class ClearBurnPolicy(val item: ImageViewerItem) : ImageViewerUiEvent
    data class PhotoViewed(val item: ImageViewerItem) : ImageViewerUiEvent
}

data class ImageViewerUiState(
    val items: List<ImageViewerItem> = emptyList(),
    val albumUuid: String? = null,
    val pinnedPhotoIds: Set<String> = emptySet(),
    val loopVideos: Boolean = false,
    val muteVideoPlayer: Boolean = false,
    val videoPlaybackSpeed: Float = 1f,
    val inputs: Inputs = Inputs(),
    val photoDestroyed: Boolean = false,
) {
    data class Inputs(
        val showControls: Boolean = false,
        val currentDialog: Dialog? = null,
    )

    enum class Dialog {
        ConfirmDelete,
        MoreMenu,
        AlbumPicker,
        DetailsSheet,
        BurnPolicy,
    }
}

const val ALBUM_UUID = "albumUuid"

@OptIn(UnstableApi::class)
@HiltViewModel(assistedFactory = ImageViewerViewModel.Factory::class)
class ImageViewerViewModel @AssistedInject constructor(
    @Assisted(ALBUM_UUID) private val albumUuid: String?,
    private val app: Application,
    private val photoRepository: PhotoRepository,
    private val albumRepository: AlbumRepository,
    private val sortRepository: SortRepository,
    private val config: Config,
    private val sessionRepository: SessionRepository,
    private val vaultFileStorage: VaultFileStorage,
    private val burnAfterReadingService: BurnAfterReadingService,
) : ObservableViewModel(app) {

    private val inputs = MutableStateFlow(ImageViewerUiState.Inputs())
    private val photoDestroyed = MutableStateFlow(false)

    val uiState = combine(
        createPhotosFlow(),
        createPinnedPhotoIdsFlow(),
        config.valuesFlow,
        inputs,
        photoDestroyed,
    ) { photos, pinnedPhotoIds, configValues, inputs, destroyed ->
        ImageViewerUiState(
            items = photos.map { photo ->
                if (photo.type.isVideo) {
                    ImageViewerItem.Video(
                        photo = photo,
                        mediaItem = createMediaItem(photo)
                    )
                } else {
                    ImageViewerItem.Image(
                        photo = photo
                    )
                }
            },
            albumUuid = albumUuid,
            pinnedPhotoIds = pinnedPhotoIds,
            loopVideos = configValues.getOrDefault(Config.IMAGE_VIEWER_LOOP_VIDEO, false) as Boolean,
            muteVideoPlayer = configValues.getOrDefault(Config.IMAGE_VIEWER_MUTE_VIDEO_PLAYER, false) as Boolean,
            videoPlaybackSpeed = configValues.getOrDefault(Config.IMAGE_VIEWER_PLAYBACK_SPEED, 1f) as Float,
            inputs = inputs,
            photoDestroyed = destroyed,
        )
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(), ImageViewerUiState())

    fun handleUiEvent(event: ImageViewerUiEvent) {
        when (event) {
            is ImageViewerUiEvent.ConfirmDelete -> viewModelScope.launch {
                photoRepository.safeDeletePhoto(event.item.photo)
            }

            is ImageViewerUiEvent.SetPinned -> viewModelScope.launch {
                albumUuid ?: return@launch
                albumRepository.setPinned(
                    photoUUIDs = listOf(event.photoUuid),
                    albumUUID = albumUuid,
                    pinned = event.pinned,
                )
            }

            is ImageViewerUiEvent.UpdateLoopVideos -> viewModelScope.launch {
                config.imageViewerLoopVideos = event.newValue
            }

            is ImageViewerUiEvent.UpdateShowControls -> inputs.update {
                it.copy(showControls = event.newValue)
            }

            is ImageViewerUiEvent.ToggleShowControls -> inputs.update { old ->
                old.copy(showControls = !old.showControls)
            }

            is ImageViewerUiEvent.ToggleMuteVideoPlayer -> viewModelScope.launch {
                config.imageViewerMuteVideoPlayer = !uiState.value.muteVideoPlayer
            }

            is ImageViewerUiEvent.UpdateCurrentDialog -> inputs.update {
                it.copy(currentDialog = event.newValue)
            }

            is ImageViewerUiEvent.UpdateVideoPlaybackSpeed -> viewModelScope.launch {
                config.imageViewerPlaybackSpeed = event.newValue
            }

            is ImageViewerUiEvent.ApplyBurnPolicy -> viewModelScope.launch {
                burnAfterReadingService.applyPolicy(event.item.photo, event.policy)
                inputs.update { it.copy(currentDialog = null) }
            }

            is ImageViewerUiEvent.ClearBurnPolicy -> viewModelScope.launch {
                burnAfterReadingService.clearPolicy(event.item.photo)
                inputs.update { it.copy(currentDialog = null) }
            }

            is ImageViewerUiEvent.PhotoViewed -> viewModelScope.launch {
                val destroyed = burnAfterReadingService.recordViewAndMaybeDestroy(event.item.photo)
                if (destroyed) {
                    photoDestroyed.value = true
                }
            }
        }
    }

    private fun createMediaItem(photo: Photo): MediaItem {
        val uri = Uri.fromFile(vaultFileStorage.resolvePath(photo.internalFileName).canonicalFile)

        return MediaItem.Builder()
            .setMimeType(photo.type.mimeType)
            .setUri(uri)
            .build()
    }

    val mediaSourceFactory: MediaSource.Factory by lazy {
        val factory = DataSource.Factory {
            AesCbcRandomAccessDataSource(
                sessionRepository = sessionRepository,
            )
        }

        ProgressiveMediaSource.Factory(factory)
    }

    /**
     * Builds the photo list flow without ever blocking the caller.
     * Sort is observed as a hot flow and combined with the photo source so the
     * list re-sorts immediately when the user changes the sort order in settings.
     */
    private fun createPhotosFlow(): Flow<List<Photo>> {
        val defaultSort = SortConfig.defaultFor(albumUuid)
        val sortFlow = sortRepository.observeSortFor(albumUuid, defaultSort)
        val sourceFlow = if (albumUuid == null) {
            sortFlow.flatMapLatest { sort -> photoRepository.observeAll(sort) }
        } else {
            sortFlow.flatMapLatest { sort ->
                albumRepository.observeAlbumWithPhotos(
                    uuid = albumUuid,
                    sort = sort,
                ).map { it.files }
            }
        }
        return sourceFlow
    }

    private fun createPinnedPhotoIdsFlow(): Flow<Set<String>> =
        albumUuid?.let(albumRepository::observePinnedPhotoUUIDs) ?: flowOf(emptySet())

    @AssistedFactory
    interface Factory {
        fun create(
            @Assisted(ALBUM_UUID) albumUuid: String?
        ): ImageViewerViewModel
    }
}
