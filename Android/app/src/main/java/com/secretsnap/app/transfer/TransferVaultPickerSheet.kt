/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import androidx.compose.foundation.Image
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.rememberModalBottomSheetState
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
fun TransferVaultPickerSheet(
    photos: List<Photo>,
    selectedUuids: Set<String>,
    onToggle: (String) -> Unit,
    onDismiss: () -> Unit,
    onConfirm: () -> Unit,
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
    ) {
        TopAppBar(
            title = { Text(stringResource(R.string.private_transfer_select_vault)) },
            navigationIcon = {
                TextButton(onClick = onDismiss) {
                    Text(stringResource(R.string.common_cancel))
                }
            },
            actions = {
                TextButton(
                    onClick = onConfirm,
                    enabled = selectedUuids.isNotEmpty(),
                ) {
                    Text(stringResource(R.string.common_ok))
                }
            },
        )

        LazyVerticalGrid(
            columns = GridCells.Adaptive(minSize = 100.dp),
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 8.dp, vertical = 4.dp),
        ) {
            items(photos, key = { it.uuid }) { photo ->
                val isSelected = selectedUuids.contains(photo.uuid)
                Box(
                    modifier = Modifier
                        .aspectRatio(1f)
                        .padding(2.dp)
                        .clickable { onToggle(photo.uuid) },
                ) {
                    Image(
                        painter = rememberEncryptedImagePainter(
                            EncryptedImageRequestData(
                                internalFileName = photo.internalThumbnailFileName,
                                mimeType = photo.type.mimeType,
                            ),
                        ),
                        contentDescription = photo.fileName,
                        contentScale = ContentScale.Crop,
                        modifier = Modifier.fillMaxSize(),
                    )
                    if (isSelected) {
                        Icon(
                            imageVector = Icons.Filled.CheckCircle,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.primary,
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .padding(4.dp),
                        )
                    }
                }
            }
        }
    }
}
