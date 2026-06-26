/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.onboarding.ui

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.compose.ui.platform.ComposeView
import androidx.fragment.app.Fragment
import androidx.navigation.fragment.findNavController
import dagger.hilt.android.AndroidEntryPoint
import com.secretsnap.app.R
import com.secretsnap.app.onboarding.ui.compose.OnboardingScreen
import com.secretsnap.app.other.extensions.finishOnBackWhileStarted
import com.secretsnap.app.other.systemBarsPadding
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.telemetry.domain.Signal
import com.secretsnap.app.telemetry.domain.TelemetryService
import javax.inject.Inject

@AndroidEntryPoint
class OnBoardingFragment : Fragment() {

    @Inject
    lateinit var config: Config

    @Inject
    lateinit var telemetryService: TelemetryService

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?,
    ): View = ComposeView(requireContext()).apply {
        setContent {
            OnboardingScreen(
                onSkip = { finish() },
                onFinish = {
                    telemetryService.signal(Signal.OnboardingFinished)
                    finish()
                },
            )
        }
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        view.systemBarsPadding()
        finishOnBackWhileStarted()
    }

    fun finish() {
        findNavController().navigate(R.id.action_onBoardingFragment_to_setupFragment)
        config.systemFirstStart = false
    }

    /** Legacy data-binding hook for [R.layout.fragment_onboarding]. */
    fun buttonClicked() {
        finish()
    }
}
