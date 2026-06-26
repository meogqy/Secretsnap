/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.imageviewer.ui.compose

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.secretsnap.app.R
import com.secretsnap.app.model.database.entity.DestructionPolicy
import com.secretsnap.app.security.BurnPolicy

@Composable
fun BurnPolicyDialog(
    visible: Boolean,
    onDismissRequest: () -> Unit,
    onConfirm: (BurnPolicy) -> Unit,
) {
    if (!visible) return

    var maxViewsText by remember { mutableStateOf("1") }
    var expiryMinutesText by remember { mutableStateOf("60") }

    AlertDialog(
        onDismissRequest = onDismissRequest,
        title = { Text(stringResource(R.string.burn_after_reading_title)) },
        text = {
            Column(modifier = Modifier.fillMaxWidth()) {
                Text(stringResource(R.string.burn_after_reading_summary))
                OutlinedTextField(
                    value = maxViewsText,
                    onValueChange = { maxViewsText = it.filter { ch -> ch.isDigit() } },
                    label = { Text(stringResource(R.string.burn_after_reading_max_views)) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 8.dp),
                    singleLine = true,
                )
                OutlinedTextField(
                    value = expiryMinutesText,
                    onValueChange = { expiryMinutesText = it.filter { ch -> ch.isDigit() } },
                    label = { Text(stringResource(R.string.burn_after_reading_expiry_minutes)) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 8.dp),
                    singleLine = true,
                )
            }
        },
        confirmButton = {
            TextButton(
                onClick = {
                    val maxViews = maxViewsText.toIntOrNull()
                    val expiryMinutes = expiryMinutesText.toIntOrNull()
                    val policy = when {
                        maxViews != null && expiryMinutes != null ->
                            BurnPolicy(
                                DestructionPolicy.EXPIRE_AND_MAX_VIEWS,
                                System.currentTimeMillis() + expiryMinutes * 60_000L,
                                maxViews,
                            )

                        maxViews != null -> BurnPolicy(DestructionPolicy.MAX_VIEWS, maxViews = maxViews)
                        expiryMinutes != null -> BurnPolicy(
                            DestructionPolicy.EXPIRE,
                            expiresAt = System.currentTimeMillis() + expiryMinutes * 60_000L,
                        )

                        else -> BurnPolicy(DestructionPolicy.NONE)
                    }
                    onConfirm(policy)
                },
            ) {
                Text(stringResource(R.string.common_ok))
            }
        },
        dismissButton = {
            TextButton(onClick = onDismissRequest) {
                Text(stringResource(R.string.common_cancel))
            }
        },
    )
}
