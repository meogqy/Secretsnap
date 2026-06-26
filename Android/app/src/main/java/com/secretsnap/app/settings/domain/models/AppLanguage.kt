/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.settings.domain.models

import com.secretsnap.app.localization.SupportedLocales

/**
 * In-app language selection. Labels use native endonyms (not translated).
 * Mirrors website/secretsnap/assets/i18n.js SUPPORTED_LANGS + LANG_SWITCHER_LABELS.
 */
enum class AppLanguage(
    /** Stored in Config (same key family as website localStorage `lubanlock.lang`). */
    val tag: String,
    /** Native label shown in the language picker. */
    val nativeLabel: String,
    /** BCP-47 tag for AppCompatDelegate; null = follow system. */
    val androidTag: String?,
) {
    System("", SupportedLocales.LANG_SWITCHER_LABELS.getValue("system"), null),
    English("en", SupportedLocales.LANG_SWITCHER_LABELS.getValue("en"), "en"),
    ChineseSimplified("zh-Hans", SupportedLocales.LANG_SWITCHER_LABELS.getValue("zh-Hans"), "zh-CN"),
    ChineseTraditional("zh-Hant", SupportedLocales.LANG_SWITCHER_LABELS.getValue("zh-Hant"), "zh-TW"),
    Japanese("ja", SupportedLocales.LANG_SWITCHER_LABELS.getValue("ja"), "ja"),
    Korean("ko", SupportedLocales.LANG_SWITCHER_LABELS.getValue("ko"), "ko"),
    German("de", SupportedLocales.LANG_SWITCHER_LABELS.getValue("de"), "de"),
    French("fr", SupportedLocales.LANG_SWITCHER_LABELS.getValue("fr"), "fr"),
    Spanish("es", SupportedLocales.LANG_SWITCHER_LABELS.getValue("es"), "es"),
    Portuguese("pt", SupportedLocales.LANG_SWITCHER_LABELS.getValue("pt"), "pt-BR"),
    Italian("it", SupportedLocales.LANG_SWITCHER_LABELS.getValue("it"), "it"),
    Russian("ru", SupportedLocales.LANG_SWITCHER_LABELS.getValue("ru"), "ru"),
    Vietnamese("vi", SupportedLocales.LANG_SWITCHER_LABELS.getValue("vi"), "vi"),
    Thai("th", SupportedLocales.LANG_SWITCHER_LABELS.getValue("th"), "th"),
    ;

    companion object {
        val selectableEntries: List<AppLanguage> = entries

        fun fromTag(tag: String?): AppLanguage {
            if (tag.isNullOrBlank()) return System
            return entries.find { it.tag == tag } ?: System
        }
    }
}
