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

package com.secretsnap.app.settings.domain

import androidx.annotation.DrawableRes
import androidx.annotation.StringRes
import com.secretsnap.app.R
import com.secretsnap.app.settings.data.Config
import com.secretsnap.app.settings.data.Config.Companion.GALLERY_START_PAGE
import com.secretsnap.app.settings.data.Config.Companion.GALLERY_START_PAGE_DEFAULT
import com.secretsnap.app.settings.data.Config.Companion.SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED
import com.secretsnap.app.settings.data.Config.Companion.SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED_DEFAULT
import com.secretsnap.app.settings.data.Config.Companion.SYSTEM_DESIGN
import com.secretsnap.app.settings.data.Config.Companion.SYSTEM_DESIGN_DEFAULT
import com.secretsnap.app.settings.domain.models.LockTimeout
import com.secretsnap.app.settings.domain.models.SettingsEnum
import com.secretsnap.app.settings.domain.models.StartPage
import com.secretsnap.app.settings.domain.models.SystemDesignEnum
import com.secretsnap.app.settings.ui.SettingsFragment

data class PreferenceScreenConfig(
    val sections: List<PreferenceSection>,
)

data class PreferenceSection(
    @get:StringRes val title: Int,
    @get:StringRes val summary: Int?,
    val preferences: List<Preference>,
)

sealed interface Preference {
    val key: String
    @get:DrawableRes val icon: Int
    @get:StringRes val title: Int

    data class Simple(
        override val key: String,
        override val icon: Int,
        override val title: Int,
        val summary: Int,
    ) : Preference

    data class Switch(
        override val key: String,
        override val icon: Int,
        override val title: Int,
        val summary: Int,
        val default: Boolean
    ) : Preference

    data class Enum<T: SettingsEnum>(
        override val key: String,
        override val icon: Int,
        override val title: Int,
        val default: T,
        val possibleValues: List<T>,
    ) : Preference
}

val PreferenceScreenConfigContent = buildList {
    add(
        PreferenceSection(
            title = R.string.settings_category_app,
            summary = null,
            preferences = listOf(
                Preference.Enum(
                    key = SYSTEM_DESIGN,
                    icon = R.drawable.ic_brush,
                    title = R.string.settings_app_design_title,
                    default = SYSTEM_DESIGN_DEFAULT,
                    possibleValues = SystemDesignEnum.entries,
                ),
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_APP_LANGUAGE,
                    icon = R.drawable.ic_community,
                    title = R.string.settings_app_language_title,
                    summary = R.string.settings_app_language_summary,
                ),
                Preference.Enum(
                    key = GALLERY_START_PAGE,
                    icon = R.drawable.ic_gallery_thumbnail,
                    title = R.string.settings_gallery_start_page_title,
                    default = GALLERY_START_PAGE_DEFAULT,
                    possibleValues = StartPage.entries,
                )
            )
        )
    )
    add(
        PreferenceSection(
            title = R.string.settings_category_security,
            summary = null,
            preferences = listOf(
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_CHANGE_PASSWORD,
                    icon = R.drawable.ic_key,
                    title = R.string.change_password_title,
                    summary = R.string.settings_security_change_password_summary,
                ),
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_DECOY_PASSWORD,
                    icon = R.drawable.ic_key,
                    title = R.string.decoy_password_title,
                    summary = R.string.decoy_password_not_configured,
                ),
                Preference.Switch(
                    key = SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED,
                    icon = R.drawable.ic_fingerprint,
                    title = R.string.settings_security_biometric_title,
                    summary = R.string.settings_security_biometric_summary,
                    default = SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED_DEFAULT,
                ),
                Preference.Enum(
                    key = Config.SECURITY_LOCK_TIMEOUT,
                    icon = R.drawable.ic_schedule,
                    title = R.string.settings_security_timeout_title,
                    default = LockTimeout.FiveMinute,
                    possibleValues = LockTimeout.entries,
                ),
                Preference.Switch(
                    key = Config.SECURITY_INTRUSION_ALERT_ENABLED,
                    icon = R.drawable.ic_warning,
                    title = R.string.settings_security_intrusion_title,
                    summary = R.string.settings_security_intrusion_summary,
                    default = Config.SECURITY_INTRUSION_ALERT_ENABLED_DEFAULT,
                ),
                Preference.Switch(
                    key = Config.SECURITY_EMERGENCY_LOCK_ENABLED,
                    icon = R.drawable.ic_screen_lock,
                    title = R.string.settings_security_emergency_lock_title,
                    summary = R.string.settings_security_emergency_lock_summary,
                    default = Config.SECURITY_EMERGENCY_LOCK_ENABLED_DEFAULT,
                ),
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_INTRUSION_RECORDS,
                    icon = R.drawable.ic_info,
                    title = R.string.settings_security_intrusion_records_title,
                    summary = R.string.settings_security_intrusion_records_summary,
                ),
                Preference.Simple(
                    key = Config.SECURITY_DIAL_LAUNCH_CODE,
                    icon = R.drawable.ic_dialpad,
                    title = R.string.settings_security_launch_code_title,
                    summary = R.string.settings_security_launch_code_summary,
                ),

                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_HIDE_APP,
                    icon = R.drawable.ic_app_blocking,
                    title = R.string.settings_security_hide_app_title,
                    summary = R.string.settings_security_hide_app_summary,
                ),
            ),
        )
    )
    add(
        PreferenceSection(
            title = R.string.settings_category_advanced,
            summary = R.string.settings_category_advanced_summary,
            preferences = listOf(
                Preference.Simple(
                    SettingsFragment.KEY_ACTION_BACKUP,
                    icon = R.drawable.ic_save_as,
                    title = R.string.settings_advanced_backup_title,
                    summary = R.string.settings_advanced_backup_summary,
                ),
                Preference.Simple(
                    SettingsFragment.KEY_ACTION_RESTORE_BACKUP,
                    icon = R.drawable.ic_backup_restore,
                    title = R.string.settings_advanced_restore_title,
                    summary = R.string.settings_advanced_restore_summary,
                ),
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_RESET,
                    icon = R.drawable.ic_warning,
                    title = R.string.settings_advanced_reset_title,
                    summary = R.string.settings_advanced_reset_summary,
                ),
            ),
        )
    )
    add(
        PreferenceSection(
            title = R.string.settings_other_title,
            summary = null,
            preferences = listOf(
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_FEEDBACK,
                    icon = R.drawable.ic_feedback,
                    title = R.string.settings_other_feedback_title,
                    summary = R.string.settings_other_feedback_summary,
                ),
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_TELEMETRY,
                    icon = R.drawable.ic_data_object,
                    title = R.string.settings_other_telemetry_title,
                    summary = R.string.settings_other_telemetry_summary,
                ),
                Preference.Simple(
                    key = SettingsFragment.KEY_ACTION_ABOUT,
                    icon = R.drawable.ic_info,
                    title = R.string.settings_other_about_title,
                    summary = R.string.settings_other_about_summary,
                ),
            ),
        )
    )
}
