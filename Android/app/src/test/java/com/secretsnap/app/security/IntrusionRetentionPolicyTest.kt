/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.security

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class IntrusionRetentionPolicyTest {

    @Test
    fun `retention constants match iOS policy`() {
        assertEquals(100, IntrusionRetentionPolicy.MAX_RECORD_COUNT)
        assertEquals(30L * 24 * 60 * 60 * 1000, IntrusionRetentionPolicy.MAX_RECORD_AGE_MILLIS)
        assertTrue(IntrusionRetentionPolicy.CAMERA_WARMUP_MILLIS >= 600L)
        assertTrue(IntrusionRetentionPolicy.CAMERA_CAPTURE_TIMEOUT_MILLIS >= 8_000L)
    }
}
