/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.localization

/**
 * Locale list aligned with website/secretsnap/scripts/locale_config.py and iOS LocalizationManager.
 */
object SupportedLocales {
    const val STORAGE_KEY = "secretsnap.lang"

    val SUPPORTED_LOCALES: List<String> = listOf(
        "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi", "th",
    )

    val LANG_SWITCHER_LABELS: Map<String, String> = mapOf(
        "system" to "System default",
        "en" to "English",
        "zh-Hans" to "简体中文",
        "zh-Hant" to "繁體中文",
        "ja" to "日本語",
        "ko" to "한국어",
        "de" to "Deutsch",
        "fr" to "Français",
        "es" to "Español",
        "pt" to "Português",
        "it" to "Italiano",
        "ru" to "Русский",
        "vi" to "Tiếng Việt",
        "th" to "ไทย",
    )

    /**
     * Normalize browser / system locale codes to a supported catalog locale (website i18n.js parity).
     */
    fun normalizeLang(code: String?): String {
        if (code.isNullOrBlank()) return "en"
        val normalized = code.trim().replace('_', '-')
        if (normalized in SUPPORTED_LOCALES) return normalized
        val base = normalized.substringBefore('-').lowercase()
        if (base == "zh") {
            if (Regex("hans|cn|sg", RegexOption.IGNORE_CASE).containsMatchIn(normalized)) {
                return "zh-Hans"
            }
            if (Regex("hant|tw|hk|mo", RegexOption.IGNORE_CASE).containsMatchIn(normalized)) {
                return "zh-Hant"
            }
        }
        if (base in SUPPORTED_LOCALES) return base
        return "en"
    }
}
