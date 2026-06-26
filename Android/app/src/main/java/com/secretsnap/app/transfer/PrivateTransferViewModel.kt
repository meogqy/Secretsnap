/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.transfer.core.PeerDescriptor
import com.secretsnap.app.model.repositories.PhotoRepository
import com.secretsnap.app.sort.domain.SortConfig
import com.secretsnap.app.sort.domain.SortRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.stateIn
import javax.inject.Inject

@HiltViewModel
class PrivateTransferViewModel @Inject constructor(
    private val transferService: PrivateTransferService,
    photoRepository: PhotoRepository,
    sortRepository: SortRepository,
) : ViewModel() {

    val uiState = transferService.state.stateIn(
        viewModelScope,
        SharingStarted.WhileSubscribed(5_000),
        PrivateTransferUiState(),
    )

    @OptIn(ExperimentalCoroutinesApi::class)
    val vaultPhotos = sortRepository
        .observeSortFor(albumUuid = null, default = SortConfig.Gallery.default)
        .flatMapLatest { sort -> photoRepository.observeAll(sort) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    fun startReceiver() = transferService.beginReceiver()
    fun startSender() = transferService.beginSender()
    fun startSenderWebRtcOnly() = transferService.beginSenderWebRtcOnly()
    fun stop() = transferService.stop()
    fun handleScannedQR(raw: String) = transferService.handleScannedQR(raw)
    fun setPendingPhotos(photos: List<Photo>) = transferService.setPendingPhotos(photos)
    fun connectToPeer(peer: PeerDescriptor) = transferService.connectToPeer(peer)

    override fun onCleared() {
        if (transferService.state.value.status == PrivateTransferStatus.IDLE) {
            transferService.stop()
        }
        super.onCleared()
    }
}
