/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.capture

import android.graphics.Bitmap
import android.graphics.Color
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.VaultService
import com.secretsnap.app.encryption.domain.models.CreateRequest
import com.secretsnap.app.encryption.domain.models.UnlockRequest
import com.secretsnap.app.encryption.domain.models.VaultProtectionType
import com.secretsnap.app.io.VaultFileStorage
import com.secretsnap.app.model.database.DATABASE_NAME
import com.secretsnap.app.model.repositories.PhotoRepository
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import java.io.File
import java.io.FileOutputStream
import javax.inject.Inject

@HiltAndroidTest
@RunWith(AndroidJUnit4::class)
class CaptureIngestInstrumentedTest {

    @get:Rule
    val hiltRule = HiltAndroidRule(this)

    @Inject lateinit var vaultCaptureService: VaultCaptureService
    @Inject lateinit var vaultService: VaultService
    @Inject lateinit var sessionRepository: SessionRepository
    @Inject lateinit var vaultFileStorage: VaultFileStorage
    @Inject lateinit var photoRepository: PhotoRepository

    @Before
    fun setUp() {
        hiltRule.inject()
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        context.deleteDatabase(DATABASE_NAME)
        runBlocking { unlockFreshVault() }
    }

    @Test
    fun photoIngest_persistsEncryptedFileAndThumbnail() = runBlocking {
        val captureFile = createTestJpeg(width = 1280, height = 960)
        try {
            val ok = vaultCaptureService.ingestCapture(
                file = captureFile,
                kind = VaultCaptureKind.PHOTO,
                validityDays = 7,
            )
            assertTrue("Photo ingest should succeed", ok)

            val photos = photoRepository.findAllPhotosByImportDateDesc()
            assertTrue("Vault should contain the new photo", photos.isNotEmpty())

            val photo = photos.first()
            assertNotNull(
                "Encrypted original should exist",
                vaultFileStorage.openEncryptedInput(photo.internalFileName),
            )
            assertNotNull(
                "Thumbnail should exist after photo capture",
                vaultFileStorage.openEncryptedInput(photo.internalThumbnailFileName),
            )
        } finally {
            captureFile.delete()
        }
    }

    private suspend fun unlockFreshVault() {
        sessionRepository.reset()
        if (!vaultService.isSetup(VaultProtectionType.Password)) {
            vaultService.create(CreateRequest.Password(TEST_PASSWORD))
        }
        val unlocked = vaultService.unlock(UnlockRequest.Password(TEST_PASSWORD)).getOrThrow()
        sessionRepository.set(unlocked.session, unlocked.scope)
    }

    private fun createTestJpeg(width: Int, height: Int): File {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val file = File(context.cacheDir, "instrumented_capture_${System.nanoTime()}.jpg")
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        bitmap.eraseColor(Color.rgb(40, 120, 200))
        FileOutputStream(file).use { out ->
            bitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
        }
        bitmap.recycle()
        return file
    }

    companion object {
        private const val TEST_PASSWORD = "instrumented-test-password"
    }
}
