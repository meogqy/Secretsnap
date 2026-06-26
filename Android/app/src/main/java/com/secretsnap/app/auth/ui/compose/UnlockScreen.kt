/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.auth.ui.compose

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.secretsnap.app.R
import com.secretsnap.app.unlock.ui.UnlockState
import com.secretsnap.app.unlock.ui.UnlockViewModel
import com.secretsnap.app.ui.theme.AppTheme

@Composable
fun UnlockScreen(
    viewModel: UnlockViewModel,
    showBiometric: Boolean,
    onUnlockClick: () -> Unit,
    onBiometricClick: () -> Unit,
) {
    val unlockState by viewModel.unlockState.collectAsStateWithLifecycle()
    val isLoading = unlockState == UnlockState.Loading
    val showPasswordError = unlockState == UnlockState.PasswordError

    AppTheme {
        AuthBackground {
            BoxWithLoading(
                isLoading = isLoading,
                loadingMessage = stringResource(R.string.common_loading),
            ) {
                AuthScrollContainer {
                    AuthGlassCard {
                        AuthHeroHeader(subtitle = stringResource(R.string.unlock_title))

                        IconPasswordField(
                            value = viewModel.password,
                            onValueChange = { viewModel.password = it },
                            placeholder = stringResource(R.string.unlock_enter_password),
                        )

                        if (showPasswordError) {
                            Text(
                                text = stringResource(R.string.unlock_wrong_password),
                                color = androidx.compose.material3.MaterialTheme.colorScheme.error,
                                style = androidx.compose.material3.MaterialTheme.typography.bodySmall,
                            )
                        }

                        AuthPrimaryButton(
                            text = stringResource(R.string.unlock_button),
                            enabled = viewModel.password.isNotEmpty() && !isLoading,
                            onClick = onUnlockClick,
                        )

                        if (showBiometric) {
                            TextButton(onClick = onBiometricClick) {
                                Text(stringResource(R.string.biometric_unlock_hint_button))
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun BoxWithLoading(
    isLoading: Boolean,
    loadingMessage: String,
    content: @Composable () -> Unit,
) {
    androidx.compose.foundation.layout.Box(modifier = Modifier.fillMaxSize()) {
        content()
        if (isLoading) {
            AuthLoadingOverlay(loadingMessage)
        }
    }
}
