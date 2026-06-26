/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.auth.ui.compose

import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.secretsnap.app.R
import com.secretsnap.app.setup.ui.SetupState
import com.secretsnap.app.setup.ui.SetupViewModel
import com.secretsnap.app.ui.theme.AppTheme

@Composable
fun SetupScreen(
    viewModel: SetupViewModel,
    onSetupClick: () -> Unit,
) {
    val setupState by viewModel.setupStateFlow.collectAsStateWithLifecycle()
    val isLoading = setupState == SetupState.LOADING
    val strength = passwordStrength(viewModel.password)
    val passwordsMismatch = viewModel.confirmPassword.isNotEmpty() &&
        viewModel.password != viewModel.confirmPassword
    val canSubmit = viewModel.validateBothPasswords() && !isLoading

    AppTheme {
        AuthBackground {
            androidx.compose.foundation.layout.Box(modifier = Modifier.fillMaxSize()) {
                AuthScrollContainer {
                    AuthGlassCard {
                        AuthHeroHeader(subtitle = stringResource(R.string.setup_create_your_password))

                        IconPasswordField(
                            value = viewModel.password,
                            onValueChange = { viewModel.password = it },
                            placeholder = stringResource(R.string.setup_enter_password),
                        )

                        if (viewModel.validatePassword()) {
                            IconPasswordField(
                                value = viewModel.confirmPassword,
                                onValueChange = { viewModel.confirmPassword = it },
                                placeholder = stringResource(R.string.setup_confirm_password),
                            )
                        }

                        PasswordStrengthBar(strength)

                        if (passwordsMismatch) {
                            Text(
                                text = stringResource(R.string.setup_password_match_warning),
                                color = MaterialTheme.colorScheme.error,
                                style = MaterialTheme.typography.bodySmall,
                            )
                        }

                        AuthPrimaryButton(
                            text = stringResource(R.string.setup_button),
                            enabled = canSubmit,
                            onClick = onSetupClick,
                        )
                    }
                }
                if (isLoading) {
                    AuthLoadingOverlay(stringResource(R.string.common_loading))
                }
            }
        }
    }
}
