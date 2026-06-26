/*
 *   Copyright 2020-2026 Leon Latsch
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

package com.secretsnap.app.encryption.domain

import com.secretsnap.app.encryption.domain.handlers.PasswordVaultProtectionHandler
import com.secretsnap.app.encryption.domain.handlers.VaultProtectionHandler
import com.secretsnap.app.encryption.domain.handlers.WrongVaultPasswordException
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.UnlockRequest
import com.secretsnap.app.encryption.domain.models.VaultProtectionType
import com.secretsnap.app.encryption.domain.models.VaultScope
import com.secretsnap.app.encryption.domain.models.VaultSession
import com.secretsnap.app.encryption.domain.models.VaultUnlockResult
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.VaultDataStore
import com.secretsnap.app.settings.data.Config
import javax.inject.Inject

class VaultService @Inject constructor(
    private val vaultProtectionRepository: VaultProtectionRepository,
    private val passwordProtectionHandler: PasswordVaultProtectionHandler,
    private val biometricProtectionHandler: VaultProtectionHandler<UnlockRequest.Biometric, CreateRequest.Biometric>,
    private val vaultFileStorage: VaultFileStorage,
    private val vaultDataStore: VaultDataStore,
    private val config: Config,
) {
    suspend fun isDecoyConfigured(): Boolean =
        isSetup(VaultProtectionType.DecoyPassword)

    suspend fun unlock(request: UnlockRequest): Result<VaultUnlockResult> = runCatching {
        when (request) {
            is UnlockRequest.Password -> unlockWithPassword(request)
            is UnlockRequest.Biometric -> unlockWithBiometric(request)
        }
    }

    suspend fun create(request: CreateRequest) {
        when (request) {
            is CreateRequest.Password -> {
                val protection = passwordProtectionHandler.create(request)
                vaultProtectionRepository.createProtection(protection)
            }
            is CreateRequest.DecoyPassword -> {
                validateDecoyPassword(request.password)
                val protection = passwordProtectionHandler.createProtection(
                    password = request.password,
                    type = VaultProtectionType.DecoyPassword,
                )
                vaultProtectionRepository.createProtection(protection)
            }
            is CreateRequest.Biometric -> {
                val protection = biometricProtectionHandler.create(request)
                vaultProtectionRepository.createProtection(protection)
            }
        }
    }

    suspend fun changeDecoyPassword(oldPassword: String, newPassword: String) {
        val protection = vaultProtectionRepository.getProtection(VaultProtectionType.DecoyPassword)
            ?: throw WrongVaultPasswordException()
        val vmk = passwordProtectionHandler.unlock(UnlockRequest.Password(oldPassword), protection)
        validateDecoyPassword(newPassword)
        vaultProtectionRepository.removeProtection(VaultProtectionType.DecoyPassword)
        val updated = passwordProtectionHandler.rewrapProtection(
            vmk = vmk,
            password = newPassword,
            type = VaultProtectionType.DecoyPassword,
        )
        vaultProtectionRepository.createProtection(updated)
    }

    suspend fun reset(type: VaultProtectionType) {
        vaultProtectionRepository.removeProtection(type)

        when (type) {
            VaultProtectionType.Password -> passwordProtectionHandler.reset()
            VaultProtectionType.Biometric -> {
                config.biometricAuthenticationEnabled = false
                biometricProtectionHandler.reset()
            }
            VaultProtectionType.DecoyPassword -> {
                vaultFileStorage.deleteAll(VaultScope.Decoy)
                vaultDataStore.wipeDecoyDatabase()
            }
        }
    }

    suspend fun isSetup(type: VaultProtectionType): Boolean {
        return vaultProtectionRepository.getProtection(type) != null
    }

    suspend fun canMigrate(type: VaultProtectionType): Boolean = when (type) {
        VaultProtectionType.Password -> passwordProtectionHandler.canMigrate()
        VaultProtectionType.Biometric -> biometricProtectionHandler.canMigrate()
        VaultProtectionType.DecoyPassword -> false
    }

    suspend fun canUnlock(): Boolean {
        val protectionsAreSetup = isSetup(VaultProtectionType.Password)
            || isSetup(VaultProtectionType.DecoyPassword)
            || isSetup(VaultProtectionType.Biometric)
        val canMigrate = passwordProtectionHandler.canMigrate() || biometricProtectionHandler.canMigrate()

        return protectionsAreSetup || canMigrate
    }

    private suspend fun unlockWithPassword(request: UnlockRequest.Password): VaultUnlockResult {
        val primaryProtection = vaultProtectionRepository.getProtection(VaultProtectionType.Password)
        if (primaryProtection != null) {
            runCatching {
                passwordProtectionHandler.unlock(request, primaryProtection)
            }.getOrNull()?.let { vmk ->
                return VaultUnlockResult(VaultSession(vmk), VaultScope.Primary)
            }
        } else if (passwordProtectionHandler.canMigrate()) {
            val migrated = passwordProtectionHandler.migrate(request)
            vaultProtectionRepository.createProtection(migrated)
            passwordProtectionHandler.onMigrationPersisted()
            val vmk = passwordProtectionHandler.unlock(request, migrated)
            return VaultUnlockResult(VaultSession(vmk), VaultScope.Primary)
        }

        val decoyProtection = vaultProtectionRepository.getProtection(VaultProtectionType.DecoyPassword)
        if (decoyProtection != null) {
            val vmk = passwordProtectionHandler.unlock(request, decoyProtection)
            return VaultUnlockResult(VaultSession(vmk), VaultScope.Decoy)
        }

        throw WrongVaultPasswordException()
    }

    private suspend fun unlockWithBiometric(request: UnlockRequest.Biometric): VaultUnlockResult {
        var protection = vaultProtectionRepository.getProtection(VaultProtectionType.Biometric)
        if (protection == null) {
            protection = biometricProtectionHandler.migrate(request)
            vaultProtectionRepository.createProtection(protection)
            biometricProtectionHandler.onMigrationPersisted()
        }

        val vmk = biometricProtectionHandler.unlock(request, protection)
        return VaultUnlockResult(VaultSession(vmk), VaultScope.Primary)
    }

    private suspend fun validateDecoyPassword(password: String) {
        val primary = vaultProtectionRepository.getProtection(VaultProtectionType.Password) ?: return
        if (runCatching { passwordProtectionHandler.unlock(UnlockRequest.Password(password), primary) }.isSuccess) {
            throw DecoyPasswordSameAsPrimaryException()
        }
    }
}
