/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.security

object IntrusionRetentionPolicy {
    const val MAX_RECORD_COUNT = 100
    const val MAX_RECORD_AGE_MILLIS = 30L * 24 * 60 * 60 * 1000
    const val CAMERA_WARMUP_MILLIS = 600L
    const val CAMERA_CAPTURE_TIMEOUT_MILLIS = 8_000L
}
