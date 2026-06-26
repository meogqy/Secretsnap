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

package com.secretsnap.app.transfer.discovery.di

import com.secretsnap.app.transfer.discovery.DiscoveryService
import com.secretsnap.app.transfer.discovery.ble.BleDiscoveryBackend
import com.secretsnap.app.transfer.discovery.nearby.NearbyDiscoveryService
import com.secretsnap.app.transfer.discovery.nsd.NsdDiscoveryService
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import dagger.multibindings.IntoSet
import javax.inject.Singleton

/**
 * Multibindings for hardware-agnostic discovery backends.
 *
 * Both FOSS and Play builds contribute:
 *  - NSD (always available on Android 8+).
 *  - Nearby (stub in FOSS, real in Play).
 *
 * Hilt enforces one-binding-per-type unless we use `IntoSet`; the router
 * receives a `Set<DiscoveryService>` and picks the first available one.
 *
 * ## Build flavour
 * FOSS overrides [provideBleDiscoveryBackend] via the FOSS source set.
 */
@Module
@InstallIn(SingletonComponent::class)
object DiscoveryBindings {

    @Provides
    @IntoSet
    @Singleton
    fun provideNsdBackend(impl: NsdDiscoveryService): DiscoveryService = impl

    @Provides
    @IntoSet
    @Singleton
    fun provideNearbyBackend(impl: NearbyDiscoveryService): DiscoveryService = impl

    @Provides
    @Singleton
    fun provideBleDiscoveryBackend(): BleDiscoveryBackend =
        com.secretsnap.app.transfer.discovery.ble.StubBleDiscoveryBackend()
}