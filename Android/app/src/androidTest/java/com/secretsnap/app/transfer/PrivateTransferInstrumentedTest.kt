/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.VaultService
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.UnlockRequest
import com.secretsnap.app.encryption.domain.models.VaultProtectionType
import com.secretsnap.app.model.database.DATABASE_NAME
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import javax.inject.Inject

@HiltAndroidTest
@RunWith(AndroidJUnit4::class)
class PrivateTransferInstrumentedTest {

    @get:Rule
    val hiltRule = HiltAndroidRule(this)

    @Inject lateinit var transferService: PrivateTransferService
    @Inject lateinit var vaultService: VaultService
    @Inject lateinit var sessionRepository: SessionRepository

    @Before
    fun setUp() {
        hiltRule.inject()
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        context.deleteDatabase(DATABASE_NAME)
        transferService.stop()
        runBlocking { unlockFreshVault() }
    }

    @Test
    fun beginReceiver_doesNotCrashAndEntersReceiverState() = runBlocking {
        transferService.beginReceiver()
        assertEquals(PrivateTransferRole.RECEIVER, transferService.state.value.role)
        assertEquals(
            PrivateTransferStatus.WAITING_FOR_SCAN,
            transferService.state.value.status,
        )
        transferService.stop()
    }

    @Test
    fun beginSender_withoutFiles_reportsSelectionMessage() = runBlocking {
        transferService.setPendingPhotos(emptyList())
        transferService.beginSender()
        assertTrue(transferService.state.value.statusMessage.isNotBlank())
        transferService.stop()
    }

    private suspend fun unlockFreshVault() {
        sessionRepository.reset()
        if (!vaultService.isSetup(VaultProtectionType.Password)) {
            vaultService.create(CreateRequest.Password(TEST_PASSWORD))
        }
        val unlocked = vaultService.unlock(UnlockRequest.Password(TEST_PASSWORD)).getOrThrow()
        sessionRepository.set(unlocked.session, unlocked.scope)
    }

    companion object {
        private const val TEST_PASSWORD = "instrumented-test-password"
    }
}
