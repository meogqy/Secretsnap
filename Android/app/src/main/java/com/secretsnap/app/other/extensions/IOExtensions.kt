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

package com.secretsnap.app.other.extensions

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import java.io.Closeable
import java.io.InputStream
import java.io.OutputStream
import javax.crypto.CipherInputStream

/**
 * Run [close] in [scope] using [Dispatchers.IO] without blocking the caller.
 *
 * Pass a lifecycle-bound scope (e.g. `viewModelScope`, `lifecycleScope`).
 * Using `GlobalScope` here would leak the resource if the host ViewModel
 * is destroyed before the dispatcher picks up the close.
 */
fun Closeable.lazyClose(scope: CoroutineScope): Job = scope.launch(Dispatchers.IO) {
    runCatching { close() }
}

/**
 * Convenience overload for [InputStream] so call-sites read naturally.
 */
fun InputStream.lazyClose(scope: CoroutineScope): Job =
    (this as Closeable).lazyClose(scope)

/**
 * Convenience overload for [OutputStream] so call-sites read naturally.
 */
fun OutputStream.lazyClose(scope: CoroutineScope): Job =
    (this as Closeable).lazyClose(scope)

/**
 * Convenience overload for [CipherInputStream] (extends [InputStream]) — no extra
 * implementation needed thanks to the [InputStream] overload.
 */
@Suppress("unused")
fun CipherInputStream.lazyClose(scope: CoroutineScope): Job =
    (this as InputStream).lazyClose(scope)
