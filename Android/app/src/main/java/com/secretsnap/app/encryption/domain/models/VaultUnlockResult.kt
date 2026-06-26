/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.encryption.domain.models

data class VaultUnlockResult(
    val session: VaultSession,
    val scope: VaultScope = VaultScope.Primary,
)
