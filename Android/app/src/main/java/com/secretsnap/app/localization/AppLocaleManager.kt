/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.localization

import android.app.Activity
import android.app.LocaleManager
import android.content.Context
import android.os.Build
import android.os.LocaleList
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import com.secretsnap.app.BuildConfig
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.settings.domain.models.AppLanguage
import timber.log.Timber

/**
 * Applies per-app locale overrides (mirrors website `lubanlock.lang` / iOS bundle locale).
 *
 * - [AppLanguage.System] clears the override → device language
 * - Other values map to Android BCP-47 tags via [AppLanguage.androidTag]
 */
object AppLocaleManager {

    fun applyStoredLocale(context: Context, config: Config) {
        val language = AppLanguage.fromTag(config.appLanguage)
        if (BuildConfig.DEBUG) {
            Timber.tag(TAG).d(
                "applyStoredLocale: pref=%s language=%s androidTag=%s",
                config.appLanguage,
                language.name,
                language.androidTag,
            )
        }
        applyLanguage(context, language)
    }

    fun applyLanguage(context: Context, language: AppLanguage) {
        val tags = language.androidTag
        val locales = if (tags.isNullOrBlank()) {
            LocaleListCompat.getEmptyLocaleList()
        } else {
            LocaleListCompat.forLanguageTags(tags)
        }

        // API 33+: sync to system LocaleManager so per-app locale is visible and applied.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val localeManager = context.getSystemService(LocaleManager::class.java)
            localeManager.applicationLocales = if (tags.isNullOrBlank()) {
                LocaleList.getEmptyLocaleList()
            } else {
                LocaleList.forLanguageTags(tags)
            }
        }

        AppCompatDelegate.setApplicationLocales(locales)

        if (BuildConfig.DEBUG) {
            Timber.tag(TAG).d(
                "setApplicationLocales: tags=%s current=%s",
                tags ?: "(system)",
                AppCompatDelegate.getApplicationLocales().toLanguageTags(),
            )
        }
    }

    /**
     * Persist choice and recreate the activity so all resources reload.
     */
    fun setLanguage(activity: Activity, config: Config, language: AppLanguage) {
        config.appLanguage = language.tag
        applyLanguage(activity, language)
        activity.recreate()
    }

    fun currentLanguage(config: Config): AppLanguage = AppLanguage.fromTag(config.appLanguage)

    private const val TAG = "AppLocaleManager"
}
