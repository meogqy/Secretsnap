/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.settings.domain

import com.secretsnap.app.settings.ui.SettingsFragment

private val decoyHiddenPreferenceKeys = setOf(
    SettingsFragment.KEY_ACTION_CHANGE_PASSWORD,
    SettingsFragment.KEY_ACTION_DECOY_PASSWORD,
    com.secretsnap.app.settings.data.Config.SECURITY_BIOMETRIC_AUTHENTICATION_ENABLED,
    com.secretsnap.app.settings.data.Config.SECURITY_INTRUSION_ALERT_ENABLED,
    com.secretsnap.app.settings.data.Config.SECURITY_EMERGENCY_LOCK_ENABLED,
    SettingsFragment.KEY_ACTION_INTRUSION_RECORDS,
    SettingsFragment.KEY_ACTION_BACKUP,
    SettingsFragment.KEY_ACTION_RESTORE_BACKUP,
    SettingsFragment.KEY_ACTION_PRIVATE_TRANSFER,
    SettingsFragment.KEY_ACTION_RESET,
)

fun filterPreferencesForDecoySession(config: PreferenceScreenConfig): PreferenceScreenConfig {
    return PreferenceScreenConfig(
        sections = config.sections.map { section ->
            section.copy(
                preferences = section.preferences.filterNot { it.key in decoyHiddenPreferenceKeys },
            )
        }.filter { it.preferences.isNotEmpty() },
    )
}
