/*
 *   Copyright 2020–2026 Leon Latsch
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

package com.secretsnap.app.security

import android.app.Activity
import android.graphics.Color
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.FrameLayout
import java.util.function.Consumer

/**
 * Core anti-leak protection: FLAG_SECURE, background overlay, and screen-recording detection.
 * Always enabled — not user-configurable.
 */
class AntiLeakShield(
    private val activity: Activity,
) {
    private var privacyOverlay: View? = null
    private var screenRecordingCallback: Consumer<Int>? = null
    var isScreenBeingRecorded: Boolean = false
        private set

    fun onResume() {
        applySecureFlag()
        registerScreenRecordingCallback()
    }

    fun onStart() {
        removePrivacyOverlay()
    }

    fun onStop() {
        showPrivacyOverlay()
    }

    fun onDestroy() {
        unregisterScreenRecordingCallback()
        removePrivacyOverlay()
    }

    fun applySecureFlag() {
        activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    private fun showPrivacyOverlay() {
        val decorView = activity.window.decorView as? ViewGroup ?: return
        if (privacyOverlay != null) return

        val overlay = View(activity).apply {
            setBackgroundColor(Color.BLACK)
            importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS
            isClickable = true
            isFocusable = true
        }
        decorView.addView(
            overlay,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
                Gravity.CENTER,
            ),
        )
        privacyOverlay = overlay
    }

    private fun removePrivacyOverlay() {
        privacyOverlay?.let { overlay ->
            (overlay.parent as? ViewGroup)?.removeView(overlay)
        }
        privacyOverlay = null
    }

    private fun registerScreenRecordingCallback() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return
        if (screenRecordingCallback != null) return

        val callback = Consumer<Int> { state ->
            isScreenBeingRecorded = state == WindowManager.SCREEN_RECORDING_STATE_VISIBLE
            if (isScreenBeingRecorded) {
                showPrivacyOverlay()
            } else if (activity.isFinishing.not()) {
                removePrivacyOverlay()
            }
        }
        screenRecordingCallback = callback
        activity.windowManager.addScreenRecordingCallback(
            activity.mainExecutor,
            callback,
        )
    }

    private fun unregisterScreenRecordingCallback() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return
        screenRecordingCallback?.let {
            activity.windowManager.removeScreenRecordingCallback(it)
        }
        screenRecordingCallback = null
        isScreenBeingRecorded = false
    }
}
