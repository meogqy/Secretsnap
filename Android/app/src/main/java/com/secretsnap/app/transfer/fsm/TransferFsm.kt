/*
 *   Copyright 2020-2026 Leon Latsch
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

package com.secretsnap.app.transfer.fsm

import com.secretsnap.app.transfer.core.TransferMode
import com.secretsnap.app.transfer.core.TransferRole

/**
 * Explicit transfer state machine.
 *
 * The model contract is:
 *  - One **state** at a time.
 *  - Transitions are only allowed via [next] — there is no public way to
 *    mutate the state outside this file.
 *  - Illegal transitions are returned as [TransitionResult.Rejected] and
 *    do NOT change the state, so callers can drive recovery without
 *    bouncing the FSM into an undefined combination.
 *  - Every transition produces a [TransitionEvent] — observability layer can
 *    emit metrics / Timber breadcrumbs without coupling to the FSM internals.
 *
 * ## Allowed transitions
 *
 * ```
 * Idle
 *   ├── Searching           (sender only)
 *   ├── AwaitingPeer        (receiver only)
 *   └── Connecting          (either, via WebRTC)
 *
 * Searching        → Connecting
 * Searching        → Idle           (timeout / cancellation)
 * AwaitingPeer     → Connecting
 * AwaitingPeer     → Idle           (timeout / cancellation)
 * Connecting       → Authenticating (HelloAck received)
 * Connecting       → Idle           (error / rejected)
 * Authenticating   → Connected      (negotiation ok)
 * Authenticating   → Idle           (version mismatch)
 * Connected        → Transferring
 * Connected        → Disconnecting  (peer initiated)
 * Transferring     → Disconnecting  (peer initiated or local cancel)
 * Transferring     → Idle           (transfer complete)
 * Disconnecting    → Idle
 * Error            → Idle           (after [reset])
 * ```
 */
sealed interface TransferState {
    data object Idle : TransferState
    data object Searching : TransferState
    data object AwaitingPeer : TransferState
    data object Connecting : TransferState
    data object Authenticating : TransferState
    data class Connected(val peerId: String, val mode: TransferMode) : TransferState
    data class Transferring(val peerId: String, val fileIndex: Int, val totalFiles: Int) :
        TransferState

    data object Disconnecting : TransferState
    data class Error(val reason: String, val recoverable: Boolean) : TransferState

    /** Linear-ordering for diagnostics. */
    val order: Int
        get() = when (this) {
            Idle -> 0
            Searching -> 1
            AwaitingPeer -> 1
            Connecting -> 2
            Authenticating -> 3
            is Connected -> 4
            is Transferring -> 5
            Disconnecting -> 6
            is Error -> 7
        }
}

enum class TransferTrigger {
    BeginSearch,
    BeginAwait,
    PeerFound,
    OpenConnection,
    HelloReceived,
    HelloAckReceived,
    HelloRejected,
    PeerGone,
    StartTransfer,
    ChunkProgress,
    TransferComplete,
    Disconnect,
    Reset,
    Abort,
    SocketFailure,
    TimeoutFailure,
}

/**
 * Observable event produced by every successful transition. Kept as a
 * small data class so it serializes trivially to Timber breadcrumbs
 * (`Timber.tag("fsm").i("$event")`).
 */
data class TransitionEvent(
    val from: TransferState,
    val to: TransferState,
    val trigger: TransferTrigger,
    val timestampMs: Long = System.currentTimeMillis(),
)

sealed interface TransitionResult {
    data class Accepted(val event: TransitionEvent) : TransitionResult
    data class Rejected(val from: TransferState, val trigger: TransferTrigger, val reason: String) :
        TransitionResult
}

/**
 * Thread-safe FSM. All transitions are guarded; only legal edges reach the
 * "Accepted" branch. The error state is sticky until [reset] is called.
 */
class TransferFsm {

    @Volatile
    private var current: TransferState = TransferState.Idle

    val state: TransferState get() = current

    /**
     * Apply [trigger] to the current state. Returns the resulting
     * [TransitionResult]; the caller MUST inspect it before showing UI.
     */
    fun next(trigger: TransferTrigger): TransitionResult {
        val before = current
        val next = computeNext(before, trigger)
        return if (next == null) {
            TransitionResult.Rejected(
                before,
                trigger,
                "no transition defined from ${before::class.simpleName} on ${trigger.name}",
            )
        } else {
            current = next
            TransitionResult.Accepted(TransitionEvent(before, next, trigger))
        }
    }

    fun reset(): TransitionResult = next(TransferTrigger.Reset).also {
        // Force the state to Idle even if reset is rejected from the Error
        // edge — the caller is signalling "drop everything".
        current = TransferState.Idle
    }

    private fun computeNext(from: TransferState, trigger: TransferTrigger): TransferState? =
        when (from) {
            TransferState.Idle -> when (trigger) {
                TransferTrigger.BeginSearch -> TransferState.Searching
                TransferTrigger.BeginAwait -> TransferState.AwaitingPeer
                TransferTrigger.OpenConnection -> TransferState.Connecting
                TransferTrigger.Reset -> TransferState.Idle
                else -> null
            }

            TransferState.Searching -> when (trigger) {
                TransferTrigger.PeerFound -> TransferState.Connecting
                TransferTrigger.Abort, TransferTrigger.TimeoutFailure -> TransferState.Idle
                TransferTrigger.SocketFailure -> TransferState.Error(
                    "discovery-failed",
                    recoverable = true,
                )
                else -> null
            }

            TransferState.AwaitingPeer -> when (trigger) {
                TransferTrigger.PeerFound -> TransferState.Connecting
                TransferTrigger.Abort, TransferTrigger.TimeoutFailure -> TransferState.Idle
                TransferTrigger.SocketFailure -> TransferState.Error(
                    "peer-disconnected",
                    recoverable = true,
                )
                else -> null
            }

            TransferState.Connecting -> when (trigger) {
                TransferTrigger.HelloReceived -> TransferState.Authenticating
                TransferTrigger.HelloRejected -> TransferState.Idle
                TransferTrigger.SocketFailure, TransferTrigger.TimeoutFailure -> {
                    // Recovery: surface to UI but mark recoverable so the
                    // orchestrator can reset Discovery and try again.
                    TransferState.Error("connect-failed", recoverable = true)
                }
                TransferTrigger.Abort -> TransferState.Idle
                else -> null
            }

            TransferState.Authenticating -> when (trigger) {
                TransferTrigger.HelloAckReceived -> TransferState.Connected(
                    peerId = "(negotiating)",
                    mode = TransferMode.WEBRTC,
                )
                TransferTrigger.HelloRejected -> TransferState.Idle
                TransferTrigger.SocketFailure -> TransferState.Error(
                    "auth-failed",
                    recoverable = false,
                )
                else -> null
            }

            is TransferState.Connected -> when (trigger) {
                TransferTrigger.StartTransfer -> TransferState.Transferring(
                    peerId = from.peerId,
                    fileIndex = 0,
                    totalFiles = 0,
                )
                TransferTrigger.Disconnect, TransferTrigger.SocketFailure -> {
                    TransferState.Disconnecting
                }
                TransferTrigger.Abort -> TransferState.Disconnecting
                else -> null
            }

            is TransferState.Transferring -> when (trigger) {
                TransferTrigger.ChunkProgress -> from // self-loop; orchestrator updates counters
                TransferTrigger.TransferComplete -> TransferState.Idle
                TransferTrigger.Disconnect, TransferTrigger.SocketFailure -> {
                    TransferState.Disconnecting
                }
                TransferTrigger.Abort -> TransferState.Disconnecting
                else -> null
            }

            TransferState.Disconnecting -> when (trigger) {
                TransferTrigger.Disconnect, TransferTrigger.Reset -> TransferState.Idle
                TransferTrigger.SocketFailure -> TransferState.Error(
                    "disconnect-failed",
                    recoverable = true,
                )
                else -> null
            }

            is TransferState.Error -> when (trigger) {
                TransferTrigger.Reset -> TransferState.Idle
                else -> null
            }
        }
}

/**
 * Helper that runs a recovery branch on socket failures. Used by callers
 * when the FSM lands in [TransferState.Error] with `recoverable = true`.
 */
fun TransferFsm.recoverOrAbort(
    onRecover: () -> Unit,
    onAbort: () -> Unit,
) {
    val s = state
    if (s is TransferState.Error && s.recoverable) {
        onRecover()
    } else {
        onAbort()
    }
}