/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.model.database

import androidx.room.withTransaction
import com.secretsnap.app.encryption.domain.SessionRepository
import com.secretsnap.app.encryption.domain.models.VaultScope
import com.secretsnap.app.model.database.dao.AlbumDao
import com.secretsnap.app.model.database.dao.PhotoDao
import com.secretsnap.app.sort.data.db.SortDao
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class VaultDataStore @Inject constructor(
    private val primaryDatabase: PhotokDatabase,
    private val decoyDatabase: DecoyDatabase,
    private val sessionRepository: SessionRepository,
) {
    val photoDao: PhotoDao
        get() = daoForScope(sessionRepository.vaultScope) { it.getPhotoDao() }

    val albumDao: AlbumDao
        get() = daoForScope(sessionRepository.vaultScope) { it.getAlbumDao() }

    val sortDao: SortDao
        get() = daoForScope(sessionRepository.vaultScope) { it.getSortDao() }

    suspend fun wipeDecoyDatabase() = withContext(Dispatchers.IO) {
        decoyDatabase.clearAllTables()
    }

    suspend fun <R> withTransaction(block: suspend () -> R): R = when (sessionRepository.vaultScope) {
        VaultScope.Primary -> primaryDatabase.withTransaction { block() }
        VaultScope.Decoy -> decoyDatabase.withTransaction { block() }
    }

    private inline fun <T> daoForScope(
        scope: VaultScope,
        selector: (RoomDatabaseWithMedia) -> T,
    ): T = when (scope) {
        VaultScope.Primary -> selector(PrimaryDatabaseAdapter(primaryDatabase))
        VaultScope.Decoy -> selector(DecoyDatabaseAdapter(decoyDatabase))
    }

    private interface RoomDatabaseWithMedia {
        fun getPhotoDao(): PhotoDao
        fun getAlbumDao(): AlbumDao
        fun getSortDao(): SortDao
    }

    private class PrimaryDatabaseAdapter(private val db: PhotokDatabase) : RoomDatabaseWithMedia {
        override fun getPhotoDao() = db.getPhotoDao()
        override fun getAlbumDao() = db.getAlbumDao()
        override fun getSortDao() = db.getSortDao()
    }

    private class DecoyDatabaseAdapter(private val db: DecoyDatabase) : RoomDatabaseWithMedia {
        override fun getPhotoDao() = db.getPhotoDao()
        override fun getAlbumDao() = db.getAlbumDao()
        override fun getSortDao() = db.getSortDao()
    }
}
