/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.encryption.integration

import com.secretsnap.app.encryption.domain.DecoyPasswordSameAsPrimaryException
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.VaultProtectionRepository
import com.secretsnap.app.encryption.domain.VaultService
import com.secretsnap.app.encryption.domain.crypto.KeyGen
import com.secretsnap.app.encryption.domain.handlers.PasswordVaultProtectionHandler
import com.secretsnap.app.encryption.domain.handlers.VaultProtectionHandler
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.UnlockRequest
import com.secretsnap.app.encryption.domain.models.VaultProtectionType
import com.secretsnap.app.encryption.domain.models.VaultScope
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.VaultDataStore
import com.secretsnap.app.settings.data.Config as AppConfig
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.every
import io.mockk.mockk
import io.mockk.slot
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class DecoyPasswordTest {

    private val keyGen = KeyGen()
    private val mockConfig = mockk<AppConfig>(relaxed = true)
    private val passwordHandler = PasswordVaultProtectionHandler(keyGen, mockConfig)
    private val mockProtectionRepository = mockk<VaultProtectionRepository>(relaxed = true)
    private val mockBiometricHandler = mockk<VaultProtectionHandler<
        com.secretsnap.app.encryption.domain.models.UnlockRequest.Biometric,
        CreateRequest.Biometric,
        >>(relaxed = true)
    private val mockVaultFileStorage = mockk<VaultFileStorage>(relaxed = true)
    private val mockVaultDataStore = mockk<VaultDataStore>(relaxed = true)

    private lateinit var sessionRepository: SessionRepository
    private lateinit var vaultService: VaultService

    private val primaryPassword = "VaultTest99!"
    private val decoyPassword = "DecoyPass88!"

    @Before
    fun setup() {
        every { mockConfig.legacyPasswordHash } returns null
        every { mockConfig.legacyUserSalt } returns null

        sessionRepository = com.secretsnap.app.encryption.data.SessionRepositoryImpl()
        vaultService = VaultService(
            vaultProtectionRepository = mockProtectionRepository,
            passwordProtectionHandler = passwordHandler,
            biometricProtectionHandler = mockBiometricHandler,
            vaultFileStorage = mockVaultFileStorage,
            vaultDataStore = mockVaultDataStore,
            config = mockConfig,
        )
    }

    @Test
    fun `decoy password uses separate scope and vmk`() = runTest {
        val primaryProtection = passwordHandler.create(CreateRequest.Password(primaryPassword))
        val decoyProtection = passwordHandler.createProtection(decoyPassword, VaultProtectionType.DecoyPassword)

        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.Password) } returns primaryProtection
        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.DecoyPassword) } returnsMany listOf(
            null,
            decoyProtection,
        )

        val primaryResult = vaultService.unlock(UnlockRequest.Password(primaryPassword)).getOrThrow()
        assertEquals(VaultScope.Primary, primaryResult.scope)

        val decoyResult = vaultService.unlock(UnlockRequest.Password(decoyPassword)).getOrThrow()
        assertEquals(VaultScope.Decoy, decoyResult.scope)
        assertFalse(
            primaryResult.session.vmk.encoded.contentEquals(decoyResult.session.vmk.encoded),
        )
    }

    @Test
    fun `decoy password cannot match primary password`() = runTest {
        val primaryProtection = passwordHandler.create(CreateRequest.Password(primaryPassword))
        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.Password) } returns primaryProtection

        val result = runCatching {
            vaultService.create(CreateRequest.DecoyPassword(primaryPassword))
        }

        assertTrue(result.exceptionOrNull() is DecoyPasswordSameAsPrimaryException)
    }

    @Test
    fun `wrong password fails when neither primary nor decoy matches`() = runTest {
        val primaryProtection = passwordHandler.create(CreateRequest.Password(primaryPassword))
        val decoyProtection = passwordHandler.createProtection(decoyPassword, VaultProtectionType.DecoyPassword)

        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.Password) } returns primaryProtection
        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.DecoyPassword) } returns decoyProtection

        val result = vaultService.unlock(UnlockRequest.Password("bad-password"))
        assertTrue(result.isFailure)
    }

    @Test
    fun `create decoy stores protection record`() = runTest {
        val primaryProtection = passwordHandler.create(CreateRequest.Password(primaryPassword))
        val captured = slot<com.secretsnap.app.encryption.domain.models.VaultProtection>()

        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.Password) } returns primaryProtection
        coEvery { mockProtectionRepository.createProtection(capture(captured)) } returns Unit

        vaultService.create(CreateRequest.DecoyPassword(decoyPassword))

        assertEquals(VaultProtectionType.DecoyPassword, captured.captured.type)
    }

    @Test
    fun `change decoy password preserves vmk`() = runTest {
        val newDecoyPassword = "NewDecoy77!"
        val decoyProtection = passwordHandler.createProtection(decoyPassword, VaultProtectionType.DecoyPassword)
        val originalVmk = passwordHandler.unlock(UnlockRequest.Password(decoyPassword), decoyProtection)
        val updatedProtectionSlot = slot<com.secretsnap.app.encryption.domain.models.VaultProtection>()

        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.DecoyPassword) } returns decoyProtection
        coEvery { mockProtectionRepository.getProtection(VaultProtectionType.Password) } returns null
        coEvery { mockProtectionRepository.removeProtection(VaultProtectionType.DecoyPassword) } returns Unit
        coEvery { mockProtectionRepository.createProtection(capture(updatedProtectionSlot)) } returns Unit

        vaultService.changeDecoyPassword(decoyPassword, newDecoyPassword)

        val rewrappedVmk = passwordHandler.unlock(
            UnlockRequest.Password(newDecoyPassword),
            updatedProtectionSlot.captured,
        )
        assertArrayEquals(originalVmk.encoded, rewrappedVmk.encoded)
    }

    @Test
    fun `reset decoy wipes decoy storage`() = runTest {
        coEvery { mockProtectionRepository.removeProtection(VaultProtectionType.DecoyPassword) } returns Unit

        vaultService.reset(VaultProtectionType.DecoyPassword)

        coVerify { mockVaultFileStorage.deleteAll(VaultScope.Decoy) }
        coVerify { mockVaultDataStore.wipeDecoyDatabase() }
    }
}
