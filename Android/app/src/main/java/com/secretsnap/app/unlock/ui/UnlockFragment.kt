/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.unlock.ui

import android.Manifest
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.ComposeView
import androidx.core.content.ContextCompat
import androidx.fragment.app.Fragment
import androidx.fragment.app.viewModels
import androidx.lifecycle.lifecycleScope
import androidx.navigation.fragment.findNavController
import dagger.hilt.android.AndroidEntryPoint
import com.secretsnap.app.BuildConfig
import com.secretsnap.app.R
import com.secretsnap.app.auth.ui.compose.UnlockScreen
import com.secretsnap.app.encryption.domain.VaultService
import com.secretsnap.app.encryption.domain.models.VaultProtectionType
import com.secretsnap.app.other.extensions.finishOnBackWhileStarted
import com.secretsnap.app.other.extensions.launchLifecycleAwareJob
import com.secretsnap.app.other.systemBarsPadding
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.settings.domain.models.StartPage
import com.secretsnap.app.uicomponnets.Dialogs
import com.secretsnap.app.uicomponnets.base.hideKeyboard
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import javax.inject.Inject

@AndroidEntryPoint
class UnlockFragment : Fragment() {

    private val viewModel: UnlockViewModel by viewModels()

    @Inject
    lateinit var config: Config

    @Inject
    lateinit var vaultService: VaultService

    private var showBiometric by mutableStateOf(false)

    private val cameraPermissionLauncher =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { }

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?,
    ): View = ComposeView(requireContext()).apply {
        setContent {
            UnlockScreen(
                viewModel = viewModel,
                showBiometric = showBiometric,
                onUnlockClick = { unlockWithPassword() },
                onBiometricClick = { viewModel.unlockWithBiometric(this@UnlockFragment) },
            )
        }
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        view.systemBarsPadding()
        finishOnBackWhileStarted()

        if (BuildConfig.DEBUG) {
            viewModel.password = "abc123"
        }

        launchLifecycleAwareJob {
            viewModel.unlockState.collect { state ->
                when (state) {
                    UnlockState.Initial, UnlockState.PasswordError, UnlockState.Loading -> Unit
                    UnlockState.Unlocked -> {
                        activity?.hideKeyboard()
                        val startPageDest = when (config.galleryStartPage) {
                            StartPage.AllFiles -> R.id.action_unlockFragment_to_galleryFragment
                            StartPage.Albums -> R.id.action_unlockFragment_to_albumsFragment
                        }
                        findNavController().navigate(startPageDest)
                    }
                    UnlockState.StartLegacyMigration -> {
                        activity?.hideKeyboard()
                        findNavController().navigate(R.id.action_unlockFragment_to_encryptionMigrationFragment)
                    }
                    UnlockState.Error -> showErrorToast()
                }
            }
        }

        lifecycleScope.launch {
            showBiometric = vaultService.isSetup(VaultProtectionType.Biometric) ||
                vaultService.canMigrate(VaultProtectionType.Biometric)
            if (showBiometric) {
                delay(500L)
                viewModel.unlockWithBiometric(fragment = this@UnlockFragment)
            }
        }
    }

    fun unlockWithPassword() {
        requestIntrusionCameraPermissionIfNeeded()
        viewModel.unlockWithPassword(viewLifecycleOwner)
    }

    private fun requestIntrusionCameraPermissionIfNeeded() {
        if (!config.securityIntrusionAlertEnabled) return
        if (ContextCompat.checkSelfPermission(requireContext(), Manifest.permission.CAMERA)
            == PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        cameraPermissionLauncher.launch(Manifest.permission.CAMERA)
    }

    private fun showErrorToast() {
        Dialogs.showLongToast(requireContext(), getString(R.string.common_error))
    }
}
