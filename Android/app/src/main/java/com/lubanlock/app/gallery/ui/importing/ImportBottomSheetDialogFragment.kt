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

package com.lubanlock.app.gallery.ui.importing

import android.net.Uri
import android.widget.Toast
import androidx.core.os.bundleOf
import androidx.fragment.app.setFragmentResult
import androidx.fragment.app.viewModels
import dagger.hilt.android.AndroidEntryPoint
import com.lubanlock.app.R
import com.lubanlock.app.model.repositories.ImportSource
import com.lubanlock.app.uicomponnets.base.processdialogs.BaseProcessBottomSheetDialogFragment


/**
 * Process Fragment to import photos.
 * Uses [ImportViewModel] for the process.
 *
 * Emits a fragment result with key [IMPORT_COMPLETED_RESULT_KEY] when the process finishes,
 * so the hosting screen (e.g. AlbumDetail) can react (e.g. navigate back to AllFiles).
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
@AndroidEntryPoint
class ImportBottomSheetDialogFragment(
    uris: List<Uri>,
    private val albumUUID: String? = "",
    private val importSource: ImportSource,
) : BaseProcessBottomSheetDialogFragment<Uri>(
    uris,
    R.string.import_importing,
    true
) {

    override val viewModel: ImportViewModel by viewModels()

    override fun prepareViewModel(items: List<Uri>?) {
        viewModel.albumUUID = albumUUID
        viewModel.importSource = importSource
        super.prepareViewModel(items?.reversed()) // Reverse list to keep order in system gallery
    }

    override fun onProcessingDone() {
        super.onProcessingDone()

        // Surface deletion feedback so the user can tell whether originals were
        // really removed (vs. only deleted from the SAF tree node).
        if (viewModel.originalDeleteFailedCount > 0) {
            val msg = "已导入 ${viewModel.importedCount} 张，" +
                "${viewModel.originalDeleteFailedCount} 张原文件无法自动删除，请到相册手动清理"
            Toast.makeText(requireContext(), msg, Toast.LENGTH_LONG).show()
        } else if (viewModel.originalDeletedCount > 0) {
            Toast.makeText(
                requireContext(),
                "已导入 ${viewModel.importedCount} 张，原文件已删除",
                Toast.LENGTH_SHORT,
            ).show()
        }

        // Notify host screen that import has finished so it can return to AllFiles
        // when the user is inside an album detail.
        parentFragmentManager.setFragmentResult(
            IMPORT_COMPLETED_RESULT_KEY,
            bundleOf(
                RESULT_ALBUM_UUID to albumUUID,
                RESULT_FAILED to viewModel.failuresOccurred,
                RESULT_IMPORTED to viewModel.importedCount,
                RESULT_DELETED to viewModel.originalDeletedCount,
                RESULT_DELETE_FAILED to viewModel.originalDeleteFailedCount,
            ),
        )
    }

    companion object {
        const val IMPORT_COMPLETED_RESULT_KEY = "import_completed"
        const val RESULT_ALBUM_UUID = "album_uuid"
        const val RESULT_FAILED = "failed"
        const val RESULT_IMPORTED = "imported"
        const val RESULT_DELETED = "deleted"
        const val RESULT_DELETE_FAILED = "delete_failed"
    }
}