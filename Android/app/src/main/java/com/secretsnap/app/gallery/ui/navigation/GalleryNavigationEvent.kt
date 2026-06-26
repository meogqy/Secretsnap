/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.ui.navigation

import android.net.Uri

sealed interface GalleryNavigationEvent {
    data class ShowToast(val text: String) : GalleryNavigationEvent
    data class StartRestoreBackup(val backupUri: Uri) : GalleryNavigationEvent
}
