/*
 *   Copyright 2020–2026 Leon Latsch
 *
 *   Licensed under the Apache License, Version 2.0 (the "License");
 *   you may not use this file except in compliance with the License.
 *   You may obtain a copy of the License at
 *
 *        http://www.apache.org/licenses/LICENSE-2.0
 *
 *   Unless required by applicable law or agreed to in writing, software
 *   distributed under the License is distributed on an "AS IS" BASIS,
 *   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *   See the License for the specific language governing permissions and
 *   limitations under the License.
 */

package com.secretsnap.app.setup.ui

import android.app.Application
import androidx.databinding.Bindable
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import com.secretsnap.app.BR
import com.secretsnap.app.encryption.domain.PasswordUtils
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.VaultService
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.UnlockRequest
import com.secretsnap.app.other.extensions.empty
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.uicomponnets.bindings.ObservableViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

/**
 * ViewModel for the setup.
 * Handles password validation, saving password, initializing the [EncryptionManager], etc.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
@HiltViewModel
class SetupViewModel @Inject constructor(
    app: Application,
    private val config: Config,
    private val vaultService: VaultService,
    private val sessionRepository: SessionRepository,
) : ObservableViewModel(app) {

    //region binding properties

    @Bindable
    var password: String = String.empty
        set(value) {
            field = value
            notifyChange(BR.password, value)
        }

    @Bindable
    var confirmPassword: String = String.empty
        set(value) {
            field = value
            notifyChange(BR.confirmPassword, value)
        }

    private val _setupStateFlow = MutableStateFlow(SetupState.SETUP)
    val setupStateFlow: StateFlow<SetupState> = _setupStateFlow.asStateFlow()

    @get:Bindable
    var setupState: SetupState = SetupState.SETUP
        set(value) {
            field = value
            _setupStateFlow.value = value
            notifyChange(BR.setupState, value)
        }

    // endregion

    /**
     * Save the password to database.
     * Validates both passwords.
     * Hashes and saves the password.
     * Initializes [EncryptionManager].
     * Called by ui.
     */
    fun onSetupClicked() = viewModelScope.launch {

        if (validateBothPasswords()) {
            setupState = SetupState.LOADING

            vaultService.create(CreateRequest.Password(password))
            vaultService.unlock(UnlockRequest.Password(password))
                .onSuccess { result ->
                    sessionRepository.set(result.session, result.scope)

                    config.justFinishedSetup = true
                    setupState = SetupState.FINISHED
                }
                .onFailure {
                    setupState = SetupState.SETUP
                }

        }
    }

    /**
     * Validate hte [password] property.
     */
    fun validatePassword() = PasswordUtils.validatePassword(password)

    /**
     * @see PasswordUtils.passwordsNotEmptyAndEqual
     */
    fun passwordsEqual() =
        PasswordUtils.passwordsNotEmptyAndEqual(password, confirmPassword)

    /**
     * @see PasswordUtils.validatePasswords
     */
    fun validateBothPasswords() = PasswordUtils.validatePasswords(password, confirmPassword)
}