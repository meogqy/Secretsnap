/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.model.database

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters
import com.secretsnap.app.model.database.dao.AlbumDao
import com.secretsnap.app.model.database.dao.PhotoDao
import com.secretsnap.app.model.database.entity.AlbumTable
import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.database.ref.AlbumPhotoCrossRefTable
import com.secretsnap.app.sort.data.db.SortDao
import com.secretsnap.app.sort.data.db.model.SortTable

const val DECOY_DATABASE_NAME = "decoy.db"
private const val DECOY_DATABASE_VERSION = 1

@Database(
    entities = [
        Photo::class,
        AlbumTable::class,
        AlbumPhotoCrossRefTable::class,
        SortTable::class,
    ],
    version = DECOY_DATABASE_VERSION,
)
@TypeConverters(Converters::class)
abstract class DecoyDatabase : RoomDatabase() {
    abstract fun getPhotoDao(): PhotoDao
    abstract fun getAlbumDao(): AlbumDao
    abstract fun getSortDao(): SortDao
}
