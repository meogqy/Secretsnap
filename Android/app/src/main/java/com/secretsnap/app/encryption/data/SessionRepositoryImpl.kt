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

package com.secretsnap.app.encryption.data

import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.models.VaultScope
import com.secretsnap.app.encryption.domain.models.VaultSession
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class SessionRepositoryImpl @Inject constructor() : SessionRepository {
    private var session: VaultSession? = null
    private var activeScope: VaultScope = VaultScope.Primary

    override val vaultScope: VaultScope
        get() = activeScope

    override val isDecoySession: Boolean
        get() = activeScope == VaultScope.Decoy

    override fun set(session: VaultSession, scope: VaultScope) {
        this.session = session
        this.activeScope = scope
    }

    override fun require(): VaultSession {
        return session ?: error("Vault is locked")
    }

    override fun reset() {
        session = null
        activeScope = VaultScope.Primary
    }
}
