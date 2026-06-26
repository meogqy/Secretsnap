/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.settings.ui.decoy

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.secretsnap.app.R

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DecoyPasswordSheet(
    visible: Boolean,
    onDismissRequest: () -> Unit,
) {
    if (!visible) return

    val viewModel = hiltViewModel<DecoyPasswordViewModel>()
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()

    ModalBottomSheet(onDismissRequest = onDismissRequest) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 24.dp, vertical = 16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(text = stringResource(R.string.decoy_password_title))
            Text(text = stringResource(R.string.decoy_password_summary))

            Text(
                text = if (uiState.isConfigured) {
                    stringResource(R.string.decoy_password_configured)
                } else {
                    stringResource(R.string.decoy_password_not_configured)
                },
            )

            if (uiState.mode == DecoyPasswordMode.Change) {
                OutlinedTextField(
                    value = uiState.currentPassword,
                    onValueChange = { viewModel.handleUiEvent(DecoyPasswordUiEvent.CurrentPasswordChanged(it)) },
                    label = { Text(stringResource(R.string.decoy_password_current)) },
                    modifier = Modifier.fillMaxWidth(),
                    singleLine = true,
                )
            }

            OutlinedTextField(
                value = uiState.password,
                onValueChange = { viewModel.handleUiEvent(DecoyPasswordUiEvent.PasswordChanged(it)) },
                label = {
                    Text(
                        if (uiState.mode == DecoyPasswordMode.Change) {
                            stringResource(R.string.decoy_password_new)
                        } else {
                            stringResource(R.string.decoy_password_enter)
                        },
                    )
                },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
            )

            OutlinedTextField(
                value = uiState.confirmPassword,
                onValueChange = { viewModel.handleUiEvent(DecoyPasswordUiEvent.ConfirmPasswordChanged(it)) },
                label = { Text(stringResource(R.string.decoy_password_confirm)) },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
            )

            uiState.errorMessage?.let { Text(text = it, color = androidx.compose.material3.MaterialTheme.colorScheme.error) }
            uiState.successMessage?.let { Text(text = it) }

            if (uiState.loading) {
                CircularProgressIndicator()
            } else {
                Button(
                    onClick = { viewModel.handleUiEvent(DecoyPasswordUiEvent.Submit) },
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Text(
                        if (uiState.mode == DecoyPasswordMode.Change) {
                            stringResource(R.string.decoy_password_change)
                        } else {
                            stringResource(R.string.decoy_password_set)
                        },
                    )
                }

                if (uiState.isConfigured) {
                    TextButton(
                        onClick = { viewModel.handleUiEvent(DecoyPasswordUiEvent.ChangeMode) },
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Text(stringResource(R.string.decoy_password_change))
                    }
                    TextButton(
                        onClick = { viewModel.handleUiEvent(DecoyPasswordUiEvent.Remove) },
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Text(stringResource(R.string.decoy_password_remove))
                    }
                } else {
                    TextButton(
                        onClick = { viewModel.handleUiEvent(DecoyPasswordUiEvent.SetMode) },
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Text(stringResource(R.string.decoy_password_set))
                    }
                }
            }
        }
    }

    if (uiState.successMessage != null) {
        AlertDialog(
            onDismissRequest = {
                viewModel.handleUiEvent(DecoyPasswordUiEvent.DismissMessages)
                onDismissRequest()
            },
            confirmButton = {
                TextButton(onClick = {
                    viewModel.handleUiEvent(DecoyPasswordUiEvent.DismissMessages)
                    onDismissRequest()
                }) {
                    Text(stringResource(R.string.common_ok))
                }
            },
            title = { Text(stringResource(R.string.decoy_password_title)) },
            text = { Text(uiState.successMessage ?: "") },
        )
    }
}
