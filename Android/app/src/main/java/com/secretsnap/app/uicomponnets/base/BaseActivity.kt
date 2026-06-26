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

package com.secretsnap.app.uicomponnets.base

import android.app.Activity
import android.content.Context.INPUT_METHOD_SERVICE
import android.os.Bundle
import android.view.inputmethod.InputMethodManager
import androidx.appcompat.app.AppCompatActivity
import com.secretsnap.app.security.AntiLeakShield
import com.secretsnap.app.settings.data.Config

/**
 * Base for all activities.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
abstract class BaseActivity : AppCompatActivity() {

    private lateinit var antiLeakShield: AntiLeakShield

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        antiLeakShield = AntiLeakShield(this)
    }

    override fun onStart() {
        super.onStart()
        antiLeakShield.onStart()
    }

    override fun onResume() {
        super.onResume()
        antiLeakShield.onResume()
    }

    override fun onStop() {
        antiLeakShield.onStop()
        super.onStop()
    }

    override fun onDestroy() {
        if (::antiLeakShield.isInitialized) {
            antiLeakShield.onDestroy()
        }
        super.onDestroy()
    }

    /**
     * Abstract [Config], must be injected in implementations.
     */
    abstract var config: Config
}

fun Activity.hideKeyboard() {
    val inputManager = getSystemService(INPUT_METHOD_SERVICE) as InputMethodManager
    inputManager.hideSoftInputFromWindow(currentFocus?.windowToken, 0)
}
