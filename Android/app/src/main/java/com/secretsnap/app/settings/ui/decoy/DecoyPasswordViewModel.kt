/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.settings.ui.decoy

import android.app.Application
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.secretsnap.app.encryption.domain.DecoyPasswordSameAsPrimaryException
import com.secretsnap.app.encryption.domain.VaultService
import com.secretsnap.app.encryption.domain.handlers.WrongVaultPasswordException
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.VaultProtectionType
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

data class DecoyPasswordUiState(
    val isConfigured: Boolean = false,
    val password: String = "",
    val confirmPassword: String = "",
    val currentPassword: String = "",
    val loading: Boolean = false,
    val errorMessage: String? = null,
    val successMessage: String? = null,
    val mode: DecoyPasswordMode = DecoyPasswordMode.Set,
)

enum class DecoyPasswordMode {
    Set,
    Change,
}

sealed interface DecoyPasswordUiEvent {
    data class PasswordChanged(val value: String) : DecoyPasswordUiEvent
    data class ConfirmPasswordChanged(val value: String) : DecoyPasswordUiEvent
    data class CurrentPasswordChanged(val value: String) : DecoyPasswordUiEvent
    data object SetMode : DecoyPasswordUiEvent
    data object ChangeMode : DecoyPasswordUiEvent
    data object Submit : DecoyPasswordUiEvent
    data object Remove : DecoyPasswordUiEvent
    data object DismissMessages : DecoyPasswordUiEvent
}

@HiltViewModel
class DecoyPasswordViewModel @Inject constructor(
    private val vaultService: VaultService,
    private val app: Application,
) : ViewModel() {

    private val _uiState = MutableStateFlow(DecoyPasswordUiState())
    val uiState = _uiState.asStateFlow()

    init {
        refreshConfiguredState()
    }

    fun handleUiEvent(event: DecoyPasswordUiEvent) {
        when (event) {
            is DecoyPasswordUiEvent.PasswordChanged -> _uiState.value = _uiState.value.copy(
                password = event.value,
                errorMessage = null,
            )
            is DecoyPasswordUiEvent.ConfirmPasswordChanged -> _uiState.value = _uiState.value.copy(
                confirmPassword = event.value,
                errorMessage = null,
            )
            is DecoyPasswordUiEvent.CurrentPasswordChanged -> _uiState.value = _uiState.value.copy(
                currentPassword = event.value,
                errorMessage = null,
            )
            DecoyPasswordUiEvent.SetMode -> _uiState.value = _uiState.value.copy(
                mode = DecoyPasswordMode.Set,
                password = "",
                confirmPassword = "",
                currentPassword = "",
                errorMessage = null,
            )
            DecoyPasswordUiEvent.ChangeMode -> _uiState.value = _uiState.value.copy(
                mode = DecoyPasswordMode.Change,
                password = "",
                confirmPassword = "",
                currentPassword = "",
                errorMessage = null,
            )
            DecoyPasswordUiEvent.Submit -> submit()
            DecoyPasswordUiEvent.Remove -> removeDecoy()
            DecoyPasswordUiEvent.DismissMessages -> _uiState.value = _uiState.value.copy(
                errorMessage = null,
                successMessage = null,
            )
        }
    }

    private fun refreshConfiguredState() = viewModelScope.launch {
        val configured = vaultService.isSetup(VaultProtectionType.DecoyPassword)
        _uiState.value = _uiState.value.copy(isConfigured = configured)
    }

    private fun submit() = viewModelScope.launch {
        val state = _uiState.value
        if (state.password != state.confirmPassword) {
            _uiState.value = state.copy(errorMessage = app.getString(com.secretsnap.app.R.string.decoy_password_mismatch))
            return@launch
        }
        if (state.password.isBlank()) {
            return@launch
        }

        _uiState.value = state.copy(loading = true, errorMessage = null)

        val result = runCatching {
            when (state.mode) {
                DecoyPasswordMode.Set -> vaultService.create(CreateRequest.DecoyPassword(state.password))
                DecoyPasswordMode.Change -> vaultService.changeDecoyPassword(
                    oldPassword = state.currentPassword,
                    newPassword = state.password,
                )
            }
        }

        result.onSuccess {
            _uiState.value = _uiState.value.copy(
                loading = false,
                isConfigured = true,
                successMessage = app.getString(com.secretsnap.app.R.string.decoy_password_set_success),
                password = "",
                confirmPassword = "",
                currentPassword = "",
            )
        }.onFailure { error ->
            val message = when (error) {
                is DecoyPasswordSameAsPrimaryException ->
                    app.getString(com.secretsnap.app.R.string.decoy_password_same_as_primary)
                is WrongVaultPasswordException ->
                    app.getString(com.secretsnap.app.R.string.decoy_password_current_wrong)
                else -> error.localizedMessage ?: app.getString(com.secretsnap.app.R.string.common_error)
            }
            _uiState.value = _uiState.value.copy(loading = false, errorMessage = message)
        }
    }

    private fun removeDecoy() = viewModelScope.launch {
        _uiState.value = _uiState.value.copy(loading = true, errorMessage = null)
        runCatching { vaultService.reset(VaultProtectionType.DecoyPassword) }
            .onSuccess {
                _uiState.value = DecoyPasswordUiState(
                    isConfigured = false,
                    successMessage = app.getString(com.secretsnap.app.R.string.decoy_password_removed),
                )
            }
            .onFailure { error ->
                _uiState.value = _uiState.value.copy(
                    loading = false,
                    errorMessage = error.localizedMessage,
                )
            }
    }
}
