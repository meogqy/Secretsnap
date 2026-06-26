/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.setup.ui

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.compose.ui.platform.ComposeView
import androidx.fragment.app.Fragment
import androidx.fragment.app.viewModels
import androidx.navigation.fragment.findNavController
import dagger.hilt.android.AndroidEntryPoint
import com.secretsnap.app.BuildConfig
import com.secretsnap.app.R
import com.secretsnap.app.auth.ui.compose.SetupScreen
import com.secretsnap.app.other.extensions.finishOnBackWhileStarted
import com.secretsnap.app.other.extensions.launchLifecycleAwareJob
import com.secretsnap.app.other.systemBarsPadding
import com.secretsnap.app.uicomponnets.Dialogs
import com.secretsnap.app.uicomponnets.base.hideKeyboard
import timber.log.Timber

@AndroidEntryPoint
class SetupFragment : Fragment() {

    private val viewModel: SetupViewModel by viewModels()

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?,
    ): View = ComposeView(requireContext()).apply {
        setContent {
            SetupScreen(
                viewModel = viewModel,
                onSetupClick = { viewModel.onSetupClicked() },
            )
        }
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        view.systemBarsPadding()
        finishOnBackWhileStarted()

        if (BuildConfig.DEBUG) {
            viewModel.password = "abc123"
            viewModel.confirmPassword = "abc123"
        }

        launchLifecycleAwareJob {
            viewModel.setupStateFlow.collect { state ->
                if (state == SetupState.FINISHED) {
                    finishSetup()
                }
            }
        }
    }

    private fun finishSetup() {
        try {
            val activity = activity
            requireNotNull(activity)
            activity.hideKeyboard()
            findNavController().navigate(SetupFragmentDirections.actionSetupFragmentToGalleryFragment())
        } catch (e: Exception) {
            Timber.e(e)
            Dialogs.showLongToast(requireContext(), getString(R.string.common_error))
        }
    }
}
