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

package com.secretsnap.app.backup.ui

import android.app.Application
import android.net.Uri
import androidx.databinding.Bindable
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import com.secretsnap.app.BR
import com.secretsnap.app.backup.data.BackupMetaData
import com.secretsnap.app.backup.domain.RestoreBackupV1
import com.secretsnap.app.backup.domain.RestoreBackupV2
import com.secretsnap.app.backup.domain.RestoreBackupV3
import com.secretsnap.app.backup.domain.RestoreBackupV4
import com.secretsnap.app.backup.domain.RestoreBackupV5
import com.secretsnap.app.backup.domain.UnlockBackupUseCase
import com.secretsnap.app.backup.domain.ValidateBackupUseCase
import com.secretsnap.app.encryption.domain.models.Session
import com.secretsnap.app.io.IO
import com.secretsnap.app.other.extensions.empty
import com.secretsnap.app.uicomponnets.bindings.ObservableViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import timber.log.Timber
import javax.inject.Inject
import com.secretsnap.app.R

/**
 * ViewModel for loading and validating a backup file.
 *
 * @since 1.0.0
 * @author Leon Latsch
 */
@HiltViewModel
class RestoreBackupViewModel @Inject constructor(
    app: Application,
    private val unlockBackup: UnlockBackupUseCase,
    private val validateBackup: ValidateBackupUseCase,
    private val io: IO,

    private val v1Strategy: RestoreBackupV1,
    private val v2Strategy: RestoreBackupV2,
    private val v3Strategy: RestoreBackupV3,
    private val v4Strategy: RestoreBackupV4,
    private val v5Strategy: RestoreBackupV5,
) : ObservableViewModel(app) {

    @Bindable
    var restoreState: RestoreState = RestoreState.INITIALIZE
        set(value) {
            field = value
            notifyChange(BR.restoreState, value)
        }

    /**
     * [BackupMetaData] holding meta data of the loaded backup.
     */
    @get:Bindable
    var metaData: BackupMetaData? = null
        set(value) {
            field = value
            notifyChange(BR.metaData, value)
        }

    /**
     * File name of the zip.
     */
    @get:Bindable
    var zipFileName: String = String.empty
        set(value) {
            field = value
            notifyChange(BR.zipFileName, value)
        }

    @get:Bindable
    var backupSize: Long = 0
        set(value) {
            field = value
            notifyChange(BR.backupSize, value)
        }

    private lateinit var fileUri: Uri

    /**
     * Load and Validate a backup file. Fill [metaData].
     */
    fun loadAndValidateBackup(uri: Uri) = viewModelScope.launch {
        fileUri = uri

        val result = withContext(Dispatchers.IO) { validateBackup(uri) }
        result
            .onFailure {
                restoreState = RestoreState.FILE_INVALID
            }
            .onSuccess {
                restoreState = RestoreState.FILE_VALID
                backupSize = it.fileSize
                zipFileName = it.fileName
                metaData = it.metaData
            }
    }

    /**
     * Restore the validated backup with the original password.
     */
    fun restoreBackup(session: Session) = viewModelScope.launch {
        restoreState = RestoreState.RESTORING

        try {
            val metaData = metaData ?: error("meta.json was loaded without success")

            val result = withContext(Dispatchers.IO) {
                val zipInputStream = io.zip.openZipInput(fileUri)
                try {
                    when (metaData) {
                        is BackupMetaData.V1 -> v1Strategy.restore(metaData, zipInputStream, session)
                        is BackupMetaData.V2 -> v2Strategy.restore(metaData, zipInputStream, session)
                        is BackupMetaData.V3 -> v3Strategy.restore(metaData, zipInputStream, session)
                        is BackupMetaData.V4 -> v4Strategy.restore(metaData, zipInputStream, session)
                        is BackupMetaData.V5 -> v5Strategy.restore(metaData, zipInputStream, session)
                    }
                } finally {
                    zipInputStream.close()
                }
            }

            restoreState = if (result.errors > 0) {
                RestoreState.FINISHED_WITH_ERRORS
            } else {
                RestoreState.FINISHED
            }
        } catch (e: Exception) {
            Timber.e(e, "Restore backup failed")
            zipFileName = getApplication<Application>().getString(R.string.common_error)
            restoreState = RestoreState.FILE_INVALID
        }
    }
}
