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

package com.secretsnap.app.ui.components

import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.colorResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.sp
import com.secretsnap.app.R

@Composable
fun AppName(
    color: Color = colorResource(R.color.appTitleColor),
    fontSize: TextUnit = 38.sp,
    modifier: Modifier = Modifier,
) {
    val appName = stringResource(R.string.app_name)
    // Lobster is Latin-only; use the platform sans-serif stack (Noto/Roboto fallback) otherwise.
    val fontFamily = if (appName.isLatinBrandText()) {
        FontFamily(Font(R.font.lobster_regular))
    } else {
        FontFamily.SansSerif
    }
    Text(
        text = appName,
        color = color,
        fontFamily = fontFamily,
        fontSize = fontSize,
        modifier = modifier
    )
}

/** True when every character is basic Latin letters, whitespace, or hyphen. */
private fun String.isLatinBrandText(): Boolean =
    all { it.isWhitespace() || it in 'A'..'Z' || it in 'a'..'z' || it == '-' }

@Preview(showBackground = true, backgroundColor = 0xFFFFFF)
@Composable
private fun AppNamePreview() {
    AppName()
}