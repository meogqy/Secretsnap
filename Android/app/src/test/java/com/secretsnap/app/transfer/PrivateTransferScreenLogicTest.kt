/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PrivateTransferScreenLogicTest {
    @Test
    fun scanInviteVisibleForReceiverWaitingOrAnswerQr() {
        assertTrue(
            shouldShowScanInvite(
                PrivateTransferUiState(
                    role = PrivateTransferRole.RECEIVER,
                    status = PrivateTransferStatus.WAITING_FOR_SCAN,
                ),
            ),
        )
        assertTrue(
            shouldShowScanInvite(
                PrivateTransferUiState(
                    role = PrivateTransferRole.RECEIVER,
                    status = PrivateTransferStatus.SHOW_ANSWER_QR,
                ),
            ),
        )
        assertFalse(
            shouldShowScanInvite(
                PrivateTransferUiState(
                    role = PrivateTransferRole.SENDER,
                    status = PrivateTransferStatus.WAITING_FOR_SCAN,
                ),
            ),
        )
        assertFalse(
            shouldShowScanInvite(
                PrivateTransferUiState(
                    role = PrivateTransferRole.RECEIVER,
                    status = PrivateTransferStatus.IDLE,
                ),
            ),
        )
    }

    @Test
    fun scanAnswerVisibleForSenderOfferOrConnected() {
        assertTrue(
            shouldShowScanAnswer(
                PrivateTransferUiState(
                    role = PrivateTransferRole.SENDER,
                    status = PrivateTransferStatus.SHOW_OFFER_QR,
                ),
            ),
        )
        assertTrue(
            shouldShowScanAnswer(
                PrivateTransferUiState(
                    role = PrivateTransferRole.SENDER,
                    status = PrivateTransferStatus.CONNECTED,
                ),
            ),
        )
        assertFalse(
            shouldShowScanAnswer(
                PrivateTransferUiState(
                    role = PrivateTransferRole.RECEIVER,
                    status = PrivateTransferStatus.SHOW_OFFER_QR,
                ),
            ),
        )
    }
}
