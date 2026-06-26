package com.secretsnap.app.gallery.duplicate

import com.secretsnap.app.model.database.entity.Photo
import com.secretsnap.app.model.database.entity.PhotoType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DuplicateReviewGroupTest {

    @Test
    fun fromGroup_keepsNewestAndSelectsOlderDuplicates() {
        val older = photo("older", importedAt = 100L)
        val newer = photo("newer", importedAt = 200L)
        val group = DuplicateReviewGroup.from(DuplicateGroup(items = listOf(older, newer)))

        assertEquals(listOf(newer, older), group.items)
        assertFalse(group.selectedForDeletion.contains(newer.uuid))
        assertTrue(group.selectedForDeletion.contains(older.uuid))
    }

    @Test
    fun toggleDeletion_preventsDeletingLastKeeper() {
        val keeper = photo("keeper", importedAt = 200L)
        val duplicate = photo("duplicate", importedAt = 100L)
        val group = DuplicateReviewGroup.from(DuplicateGroup(items = listOf(keeper, duplicate)))

        val toggledKeeper = group.toggleDeletion(keeper)
        assertEquals(group, toggledKeeper)
    }

    @Test
    fun selectAllDuplicatesForDeletion_selectsAllExceptFirst() {
        val first = photo("first", importedAt = 300L)
        val second = photo("second", importedAt = 200L)
        val third = photo("third", importedAt = 100L)
        val group = DuplicateReviewGroup.from(DuplicateGroup(items = listOf(first, second, third)))

        val selected = group.selectAllDuplicatesForDeletion()
        assertEquals(setOf(second.uuid, third.uuid), selected.selectedForDeletion)
    }

    private fun photo(name: String, importedAt: Long): Photo =
        Photo(
            fileName = "$name.jpg",
            importedAt = importedAt,
            type = PhotoType.JPEG,
            size = 1L,
            lastModified = null,
            uuid = name,
        )
}
