/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.albums.detail.ui

import android.net.Uri
import android.widget.Toast
import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentManager
import androidx.navigation.fragment.findNavController
import com.secretsnap.app.backup.ui.RestoreBackupDialogFragment
import com.secretsnap.app.other.extensions.show
import javax.inject.Inject

class AlbumDetailNavigator @Inject constructor() {

    fun navigate(event: NavigationEvent, fragment: Fragment) {
        when (event) {
            NavigationEvent.Close -> fragment.findNavController().navigateUp()
            is NavigationEvent.ShowToast -> showToast(event, fragment)
            is NavigationEvent.StartRestoreBackup -> startRestoreBackup(event.backupUri, fragment.childFragmentManager)
        }
    }

    private fun startRestoreBackup(backupUri: Uri, fragmentManager: FragmentManager) {
        RestoreBackupDialogFragment.newInstance(backupUri).show(fragmentManager)
    }

    private fun showToast(event: NavigationEvent.ShowToast, fragment: Fragment) {
        fragment.context?.let { context ->
            Toast.makeText(context, event.text, Toast.LENGTH_LONG).show()
        }
    }

    sealed interface NavigationEvent {
        data object Close : NavigationEvent
        data class ShowToast(val text: String) : NavigationEvent
        data class StartRestoreBackup(val backupUri: Uri) : NavigationEvent
    }
}
