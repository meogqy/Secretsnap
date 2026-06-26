/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.duplicate

import androidx.compose.foundation.Image
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.Checkbox
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.secretsnap.app.R
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.transcoding.compose.model.EncryptedImageRequestData
import com.secretsnap.app.transcoding.compose.rememberEncryptedImagePainter
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DuplicateScanOptionsSheet(
    mode: DuplicateScanMode,
    visible: Boolean,
    onDismissRequest: () -> Unit,
    onSearch: () -> Unit,
) {
    if (!visible) return

    ModalBottomSheet(onDismissRequest = onDismissRequest) {
        Column(
            modifier = Modifier.padding(horizontal = 24.dp, vertical = 16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text(
                text = stringResource(mode.optionsTitleRes),
                style = MaterialTheme.typography.titleLarge,
            )
            Text(
                text = stringResource(mode.optionLabelRes),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Button(
                onClick = onSearch,
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(stringResource(R.string.duplicate_scan_search))
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DuplicateScanProgressSheet(
    state: DuplicateScanUiState.Scanning,
    visible: Boolean,
    onDismissRequest: () -> Unit,
) {
    if (!visible) return

    ModalBottomSheet(
        onDismissRequest = onDismissRequest,
        sheetGesturesEnabled = false,
    ) {
        Column(
            modifier = Modifier.padding(24.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(
                text = stringResource(state.mode.scanTitleRes),
                style = MaterialTheme.typography.titleMedium,
            )
            LinearProgressIndicator(
                progress = { state.progress.coerceIn(0f, 1f) },
                modifier = Modifier.fillMaxWidth(),
            )
            Text(
                text = state.status,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DuplicateReviewSheet(
    state: DuplicateScanUiState.Review,
    visible: Boolean,
    onDismissRequest: () -> Unit,
    onToggleSelection: (groupIndex: Int, photo: Photo) -> Unit,
    onSelectAllDuplicates: () -> Unit,
    onDeleteSelected: () -> Unit,
    selectedCount: Int,
) {
    if (!visible) return

    ModalBottomSheet(onDismissRequest = onDismissRequest) {
        Column(modifier = Modifier.padding(bottom = 24.dp)) {
            Text(
                text = stringResource(state.mode.optionsTitleRes),
                style = MaterialTheme.typography.titleLarge,
                modifier = Modifier.padding(horizontal = 24.dp, vertical = 8.dp),
            )
            TextButton(
                onClick = onSelectAllDuplicates,
                modifier = Modifier.padding(horizontal = 16.dp),
            ) {
                Text(stringResource(R.string.duplicate_review_select_all))
            }
            LazyColumn {
                itemsIndexed(state.groups, key = { _, group -> group.id }) { groupIndex, group ->
                    Card(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp, vertical = 8.dp),
                    ) {
                        Column(modifier = Modifier.padding(12.dp)) {
                            group.items.forEach { photo ->
                                DuplicateReviewRow(
                                    photo = photo,
                                    checked = group.selectedForDeletion.contains(photo.uuid),
                                    onToggle = { onToggleSelection(groupIndex, photo) },
                                )
                            }
                        }
                    }
                }
            }
            Button(
                onClick = onDeleteSelected,
                enabled = selectedCount > 0,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp, vertical = 8.dp),
            ) {
                Text(stringResource(R.string.duplicate_review_delete_selected, selectedCount))
            }
        }
    }
}

@Composable
private fun DuplicateReviewRow(
    photo: Photo,
    checked: Boolean,
    onToggle: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onToggle)
            .padding(vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Image(
            painter = rememberEncryptedImagePainter(
                EncryptedImageRequestData(
                    internalFileName = photo.internalThumbnailFileName,
                    mimeType = photo.type.mimeType,
                ),
            ),
            contentDescription = null,
            modifier = Modifier
                .weight(0.35f)
                .aspectRatio(1f),
            contentScale = ContentScale.Crop,
        )
        Text(
            text = photo.fileName,
            modifier = Modifier.weight(1f),
            style = MaterialTheme.typography.bodyMedium,
        )
        Checkbox(checked = checked, onCheckedChange = { onToggle() })
    }
}
