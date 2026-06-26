/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.duplicate

import com.secretsnap.app.model.database.entity.Photo

data class DuplicateGroup(
    val items: List<Photo>,
) {
    val keeper: Photo
        get() = items.maxByOrNull { it.importedAt } ?: items.first()

    val removable: List<Photo>
        get() = items.filter { it.uuid != keeper.uuid }
}

data class DuplicateReviewGroup(
    val items: List<Photo>,
    val selectedForDeletion: Set<String>,
) {
    val id: String = items.joinToString("-") { it.uuid }

    val deletablePhotos: List<Photo>
        get() = items.filter { selectedForDeletion.contains(it.uuid) }

    companion object {
        fun from(group: DuplicateGroup): DuplicateReviewGroup {
            val sorted = group.items.sortedByDescending { it.importedAt }
            val keeperId = group.keeper.uuid
            return DuplicateReviewGroup(
                items = sorted,
                selectedForDeletion = sorted.filter { it.uuid != keeperId }.map { it.uuid }.toSet(),
            )
        }
    }

    fun toggleDeletion(photo: Photo): DuplicateReviewGroup {
        val selected = selectedForDeletion.toMutableSet()
        if (selected.contains(photo.uuid)) {
            selected.remove(photo.uuid)
        } else {
            val keeperCount = items.count { !selected.contains(it.uuid) }
            if (keeperCount <= 1) return this
            selected.add(photo.uuid)
        }
        return copy(selectedForDeletion = selected)
    }

    fun selectAllDuplicatesForDeletion(): DuplicateReviewGroup {
        if (items.size <= 1) return this
        return copy(selectedForDeletion = items.drop(1).map { it.uuid }.toSet())
    }
}

enum class DuplicateScanMode {
    EXACT,
    SIMILAR,
    ;

    val optionsTitleRes: Int
        get() = when (this) {
            EXACT -> com.secretsnap.app.R.string.duplicate_scan_exact_title
            SIMILAR -> com.secretsnap.app.R.string.duplicate_scan_similar_title
        }

    val optionLabelRes: Int
        get() = when (this) {
            EXACT -> com.secretsnap.app.R.string.duplicate_scan_exact_option
            SIMILAR -> com.secretsnap.app.R.string.duplicate_scan_similar_option
        }

    val scanTitleRes: Int
        get() = when (this) {
            EXACT -> com.secretsnap.app.R.string.duplicate_scan_exact_progress
            SIMILAR -> com.secretsnap.app.R.string.duplicate_scan_similar_progress
        }

    val emptyHintRes: Int
        get() = when (this) {
            EXACT -> com.secretsnap.app.R.string.duplicate_scan_exact_empty
            SIMILAR -> com.secretsnap.app.R.string.duplicate_scan_similar_empty
        }

    val resultHintRes: Int
        get() = when (this) {
            EXACT -> com.secretsnap.app.R.string.duplicate_scan_exact_result
            SIMILAR -> com.secretsnap.app.R.string.duplicate_scan_similar_result
        }
}

sealed interface DuplicateScanUiState {
    data object Hidden : DuplicateScanUiState
    data class Options(val mode: DuplicateScanMode) : DuplicateScanUiState
    data class Scanning(
        val mode: DuplicateScanMode,
        val progress: Float,
        val status: String,
    ) : DuplicateScanUiState

    data class Review(
        val mode: DuplicateScanMode,
        val groups: List<DuplicateReviewGroup>,
    ) : DuplicateScanUiState
}
