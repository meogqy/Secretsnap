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

package com.secretsnap.app.encryption.di

import dagger.Binds
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import com.secretsnap.app.encryption.data.SessionRepositoryImpl
import com.secretsnap.app.encryption.data.VaultProtectionRepositoryImpl
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.VaultProtectionRepository
import com.secretsnap.app.encryption.domain.crypto.CbcCryptoEngine
import com.secretsnap.app.encryption.domain.crypto.CryptoEngine
import com.secretsnap.app.encryption.domain.handlers.BiometricVaultProtectionHandler
import com.secretsnap.app.encryption.domain.handlers.PasswordVaultProtectionHandler
import com.secretsnap.app.encryption.domain.handlers.VaultProtectionHandler
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.UnlockRequest
import com.secretsnap.app.model.database.PhotokDatabase

@Module
@InstallIn(SingletonComponent::class)
interface EncryptionBindingModule {

    @Binds
    fun bindVaultProtectionRepository(impl: VaultProtectionRepositoryImpl): VaultProtectionRepository

    @Binds
    fun bindPasswordUnlocker(impl: PasswordVaultProtectionHandler): VaultProtectionHandler<UnlockRequest.Password, CreateRequest.Password>

    @Binds
    fun bindBiometricUnlocker(impl: BiometricVaultProtectionHandler): VaultProtectionHandler<UnlockRequest.Biometric, CreateRequest.Biometric>

    @Binds
    fun bindSessionRepository(impl: SessionRepositoryImpl): SessionRepository

    @Binds
    fun bindCryptoEngine(impl: CbcCryptoEngine): CryptoEngine
}

@Module
@InstallIn(SingletonComponent::class)
class EncryptionModule {

    @Provides
    fun provideVaultProtectionDao(database: PhotokDatabase) = database.getVaultProtectionDao()
}