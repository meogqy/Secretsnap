/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class TransferLocalizationTest {

    private fun resolveStringsFile(folder: String): File {
        val rel = "src/main/res/$folder/strings.xml"
        var dir: File? = File(System.getProperty("user.dir"))
        while (dir != null) {
            val candidate = dir.resolve(rel)
            if (candidate.isFile) return candidate
            dir = dir.parentFile
        }
        error("Could not locate $rel from ${System.getProperty("user.dir")}")
    }

    @Test
    fun englishAndChinesePrivateTransferStringsAligned() {
        val en = parseAndroidStrings(resolveStringsFile("values"))
        val zh = parseAndroidStrings(resolveStringsFile("values-zh-rCN"))

        val enKeys = en.keys.filter { it.startsWith("private_transfer_") }.toSet()
        val zhKeys = zh.keys.filter { it.startsWith("private_transfer_") }.toSet()

        val missingInZh = enKeys - zhKeys
        val missingInEn = zhKeys - enKeys
        assertTrue("Missing zh translations: $missingInZh", missingInZh.isEmpty())
        assertTrue("Extra zh-only keys: $missingInEn", missingInEn.isEmpty())

        val identical = enKeys.filter { key ->
            val formatOnly = key.endsWith("_selected_count") || key.endsWith("_received_count")
            !formatOnly && en.getValue(key) == zh.getValue(key)
        }
        assertTrue(
            "Untranslated private_transfer keys:\n${identical.joinToString("\n")}",
            identical.isEmpty(),
        )
        assertEquals(enKeys.size, zhKeys.size)
    }

    private fun parseAndroidStrings(file: File): Map<String, String> {
        val doc = DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(file)
        val nodes = doc.getElementsByTagName("string")
        val out = linkedMapOf<String, String>()
        for (i in 0 until nodes.length) {
            val node = nodes.item(i) as Element
            val name = node.getAttribute("name")
            if (name.isNotBlank()) {
                out[name] = node.textContent.trim()
            }
        }
        return out
    }
}
