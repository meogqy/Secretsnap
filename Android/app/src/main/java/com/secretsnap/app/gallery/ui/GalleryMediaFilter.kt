/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.gallery.ui

import com.secretsnap.app.R
import com.secretsnap.app.model.database.entity.Photo

enum class GalleryMediaFilter {
    ALL,
    PHOTOS,
    VIDEOS,
    ;

    val labelRes: Int
        get() = when (this) {
            ALL -> R.string.gallery_filter_all
            PHOTOS -> R.string.gallery_filter_photos
            VIDEOS -> R.string.gallery_filter_videos
        }
}

fun filterPhotos(photos: List<Photo>, filter: GalleryMediaFilter): List<Photo> =
    when (filter) {
        GalleryMediaFilter.ALL -> photos
        GalleryMediaFilter.PHOTOS -> photos.filter { !it.type.isVideo }
        GalleryMediaFilter.VIDEOS -> photos.filter { it.type.isVideo }
    }
