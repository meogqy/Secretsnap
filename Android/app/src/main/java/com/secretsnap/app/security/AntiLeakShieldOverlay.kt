/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.security

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color

@Composable
fun AntiLeakShieldOverlay(visible: Boolean, modifier: Modifier = Modifier) {
    if (!visible) return

    Box(
        modifier = modifier
            .fillMaxSize()
            .background(Color.Black),
    )
}
