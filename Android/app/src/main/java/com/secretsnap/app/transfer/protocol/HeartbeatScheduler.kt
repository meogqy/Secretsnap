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

package com.secretsnap.app.transfer.protocol

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import timber.log.Timber
import java.util.concurrent.atomic.AtomicLong

/**
 * Application-layer heartbeat scheduler. Decoupled from any specific
 * transport so it can drive both WebRTC DataChannel and the Native socket.
 *
 * Lifecycle:
 *  - Sender: emits a PING every [ProtocolEnvelope.PING_INTERVAL_MS] whenever
 *    no business frame has been written in that window. Resets its pending
 *    deadline whenever it sees a PONG or sends a frame.
 *  - Receiver: on receipt of a PING immediately echoes a PONG. If two
 *    PING_INTERVAL_MS windows pass without any inbound traffic (business or
 *    PONG), the [onTimeout] callback fires and the caller aborts the session.
 *
 * The scheduler never blocks; all timers are coroutine `delay()` calls so
 * cancellation is honoured the moment the parent scope ends.
 */
class HeartbeatScheduler(
    private val scope: CoroutineScope,
    private val transport: HeartbeatTransport,
    private val intervalMs: Long = ProtocolEnvelope.PING_INTERVAL_MS,
    private val timeoutMs: Long = ProtocolEnvelope.PING_TIMEOUT_MS,
    private val onTimeout: () -> Unit,
) {
    /**
     * Abstraction over the wire — the caller passes in whatever function
     * sends a frame and whatever function reports inbound frames. This lets
     * the scheduler work equally well with WebRTC DataChannel, native
     * sockets, or test fakes.
     */
    interface HeartbeatTransport {
        /** Fire-and-forget send; should be safe to call from any thread. */
        fun send(bytes: ByteArray)

        /**
         * Mark "I just sent/received a frame" — this resets the timeout
         * counter so a busy transfer doesn't false-positive on heartbeat loss.
         */
        fun markActivity()
    }

    private val lastInboundMs = AtomicLong(System.currentTimeMillis())
    private val lastPingSentMs = AtomicLong(0L)
    private val awaitingPongMs = AtomicLong(0L)

    @Volatile private var job: Job? = null

    fun start() {
        if (job?.isActive == true) return
        job = scope.launch(Dispatchers.Default) {
            lastInboundMs.set(System.currentTimeMillis())
            while (true) {
                delay(intervalMs)
                tick()
            }
        }
    }

    fun stop() {
        job?.cancel()
        job = null
    }

    /**
     * Call from the inbound frame dispatcher. Returns the PONG bytes to send
     * back if the frame was a PING and the caller should reply immediately;
     * otherwise returns null.
     */
    fun onInbound(frame: ByteArray): ByteArray? {
        val envelope = ProtocolEnvelope.decode(frame) ?: run {
            // Not a heartbeat envelope — it's a regular SNAP business frame.
            markActivity()
            return null
        }
        markActivity()
        return when (envelope.kind) {
            ProtocolEnvelope.KIND_PING -> {
                val ping = envelope.payload as? ProtocolEnvelope.Ping ?: return null
                transport.send(
                    ProtocolEnvelope.encode(
                        ProtocolEnvelope.Pong(
                            sessionId = ping.sessionId,
                            timestampMs = System.currentTimeMillis(),
                            echoedTimestampMs = ping.timestampMs,
                        ),
                    ),
                )
                null
            }
            ProtocolEnvelope.KIND_PONG -> {
                val pong = envelope.payload as? ProtocolEnvelope.Pong ?: return null
                awaitingPongMs.set(0L)
                Timber.v("heartbeat pong rtt=${System.currentTimeMillis() - pong.echoedTimestampMs}ms")
                null
            }
            else -> null
        }
    }

    private fun tick() {
        val now = System.currentTimeMillis()
        val sinceInbound = now - lastInboundMs.get()
        val awaiting = awaitingPongMs.get()

        // PING cadence — only emit when the channel has been quiet.
        if (sinceInbound >= intervalMs && awaiting == 0L) {
            transport.send(
                ProtocolEnvelope.encode(
                    ProtocolEnvelope.Ping(
                        sessionId = "",
                        timestampMs = now,
                    ),
                ),
            )
            lastPingSentMs.set(now)
            awaitingPongMs.set(now)
            return
        }

        // Timeout — PING sent but no PONG or business frame arrived.
        if (awaiting != 0L && now - awaiting > timeoutMs) {
            Timber.w("heartbeat timeout after ${now - awaiting}ms, aborting session")
            awaitingPongMs.set(0L)
            onTimeout()
        }
    }

    private fun markActivity() {
        lastInboundMs.set(System.currentTimeMillis())
        awaitingPongMs.set(0L)
    }
}