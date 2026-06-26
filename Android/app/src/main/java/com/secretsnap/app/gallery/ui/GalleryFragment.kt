/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.ui

import android.content.ActivityNotFoundException
import android.net.Uri
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.ComposeView
import androidx.core.content.FileProvider
import androidx.fragment.app.Fragment
import androidx.fragment.app.viewModels
import androidx.lifecycle.lifecycleScope
import androidx.navigation.fragment.findNavController
import coil.ImageLoader
import com.secretsnap.app.R
import com.secretsnap.app.capture.VaultCaptureKind
import com.secretsnap.app.capture.VaultCaptureService
import com.secretsnap.app.capture.ui.VaultCaptureLaunchers
import com.secretsnap.app.gallery.ui.compose.GalleryScreen
import com.secretsnap.app.gallery.ui.navigation.GalleryNavigator
import com.secretsnap.app.gallery.ui.navigation.PhotoActionsNavigator
import com.secretsnap.app.other.IntentGuards
import com.secretsnap.app.other.extensions.finishOnBackWhileStarted
import com.secretsnap.app.other.extensions.getBaseApplication
import com.secretsnap.app.other.extensions.launchLifecycleAwareJob
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.settings.domain.models.StartPage
import com.secretsnap.app.settings.ui.compose.LocalConfig
import com.secretsnap.app.transcoding.compose.LocalEncryptedImageLoader
import com.secretsnap.app.transcoding.di.EncryptedImageLoader
import com.secretsnap.app.ui.LocalFragment
import dagger.hilt.android.AndroidEntryPoint
import java.io.File
import javax.inject.Inject
import kotlinx.coroutines.launch

@AndroidEntryPoint
class GalleryFragment : Fragment() {

    private val viewModel: GalleryViewModel by viewModels()

    @Inject lateinit var navigator: GalleryNavigator
    @Inject lateinit var photoActionsNavigator: PhotoActionsNavigator
    @Inject lateinit var config: Config
    @Inject lateinit var vaultCaptureService: VaultCaptureService

    @EncryptedImageLoader
    @Inject lateinit var encryptedImageLoader: ImageLoader

    private var pendingCaptureFile: File? = null

    private val takePictureLauncher =
        registerForActivityResult(ActivityResultContracts.TakePicture()) { success ->
            onCaptureResult(success, VaultCaptureKind.PHOTO)
        }

    private val captureVideoLauncher =
        registerForActivityResult(ActivityResultContracts.CaptureVideo()) { success ->
            onCaptureResult(success, VaultCaptureKind.VIDEO)
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        savedInstanceState?.getString(KEY_PENDING_CAPTURE_PATH)?.let { path ->
            val restored = File(path)
            if (restored.exists()) pendingCaptureFile = restored
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        pendingCaptureFile?.absolutePath?.let { outState.putString(KEY_PENDING_CAPTURE_PATH, it) }
    }

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?,
    ): View = ComposeView(requireContext()).apply {
        setContent {
            CompositionLocalProvider(
                LocalEncryptedImageLoader provides encryptedImageLoader,
                LocalConfig provides config,
                LocalFragment provides this@GalleryFragment,
            ) {
                GalleryScreen(
                    viewModel = viewModel,
                    onPrivateTransfer = {
                        findNavController().navigate(R.id.action_galleryFragment_to_privateTransferFragment)
                    },
                    initialValidityDays = config.captureValidityDays,
                    captureLaunchers = VaultCaptureLaunchers(
                        onLaunchPhoto = { launchPhotoCapture() },
                        onLaunchVideo = { launchVideoCapture() },
                    ),
                    onIngestCapture = { file, kind, validityDays ->
                        ingestCapture(file, kind, validityDays)
                    },
                )
            }
        }
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        finishOnBackWhileStarted(
            enabled = config.galleryStartPage == StartPage.AllFiles,
        )

        launchLifecycleAwareJob {
            viewModel.eventsFlow.collect { event ->
                navigator.navigate(event, this)
            }
        }

        launchLifecycleAwareJob {
            viewModel.photoActions.collect { action ->
                photoActionsNavigator.navigate(action, findNavController(), this)
            }
        }
    }

    private fun launchPhotoCapture() {
        val uri = createCaptureUri("jpg") ?: return
        val intent = android.content.Intent(android.provider.MediaStore.ACTION_IMAGE_CAPTURE)
        activity?.getBaseApplication()?.markExternalCapturePending()
        try {
            if (IntentGuards.isResolvable(requireContext(), intent)) {
                takePictureLauncher.launch(uri)
            } else {
                Toast.makeText(
                    requireContext(),
                    R.string.capture_no_camera_app,
                    Toast.LENGTH_LONG,
                ).show()
            }
        } catch (e: ActivityNotFoundException) {
            Toast.makeText(
                requireContext(),
                R.string.capture_no_camera_app,
                Toast.LENGTH_LONG,
            ).show()
        } catch (e: SecurityException) {
            Toast.makeText(
                requireContext(),
                R.string.capture_launch_failed,
                Toast.LENGTH_LONG,
            ).show()
        }
    }

    private fun launchVideoCapture() {
        val uri = createCaptureUri("mp4") ?: return
        val intent = android.content.Intent(android.provider.MediaStore.ACTION_VIDEO_CAPTURE)
        activity?.getBaseApplication()?.markExternalCapturePending()
        try {
            if (IntentGuards.isResolvable(requireContext(), intent)) {
                captureVideoLauncher.launch(uri)
            } else {
                Toast.makeText(
                    requireContext(),
                    R.string.capture_no_camera_app,
                    Toast.LENGTH_LONG,
                ).show()
            }
        } catch (e: ActivityNotFoundException) {
            Toast.makeText(
                requireContext(),
                R.string.capture_no_camera_app,
                Toast.LENGTH_LONG,
            ).show()
        } catch (e: SecurityException) {
            Toast.makeText(
                requireContext(),
                R.string.capture_launch_failed,
                Toast.LENGTH_LONG,
            ).show()
        }
    }

    private fun createCaptureUri(extension: String): Uri? {
        val dir = File(requireContext().cacheDir, "vault_capture").apply { mkdirs() }
        val file = File.createTempFile("capture_", ".$extension", dir)
        pendingCaptureFile = file
        return try {
            FileProvider.getUriForFile(
                requireContext(),
                "${requireContext().packageName}.fileprovider",
                file,
            )
        } catch (e: IllegalArgumentException) {
            // file_paths.xml is missing the path that contains the temp file. Should never
            // happen because we cache under cacheDir which is declared, but log gracefully.
            android.util.Log.e(
                "GalleryFragment",
                "FileProvider config mismatch for ${file.absolutePath}",
                e,
            )
            file.delete()
            null
        }
    }

    private fun onCaptureResult(success: Boolean, kind: VaultCaptureKind) {
        // markExternalCapturePending via application context (Fragment.activity
        // can be null when MIUI's camera activity returns through a saved-state
        // path; using getBaseApplication() would NPE in that race).
        runCatching {
            activity?.application?.let { (it as? com.secretsnap.app.BaseApplication)?.markExternalCapturePending() }
        }
        if (success) {
            ingestPendingCapture(kind)
        } else {
            pendingCaptureFile?.delete()
            pendingCaptureFile = null
        }
    }

    private fun ingestPendingCapture(kind: VaultCaptureKind) {
        val file = pendingCaptureFile ?: return
        pendingCaptureFile = null
        ingestCapture(file, kind, config.captureValidityDays)
    }

    private fun ingestCapture(file: File, kind: VaultCaptureKind, validityDays: Int) {
        val appContext = requireContext().applicationContext
        viewLifecycleOwner.lifecycleScope.launch {
            runCatching {
                val ok = vaultCaptureService.ingestCapture(file, kind, validityDays)
                if (!isAdded) return@launch
                if (!ok) {
                    Toast.makeText(appContext, R.string.capture_ingest_failed, Toast.LENGTH_LONG).show()
                }
            }.onFailure {
                if (!isAdded) return@onFailure
                Toast.makeText(appContext, R.string.capture_ingest_failed, Toast.LENGTH_LONG).show()
            }
        }
    }

    companion object {
        private const val KEY_PENDING_CAPTURE_PATH = "gallery.pending_capture_path"
    }
}
