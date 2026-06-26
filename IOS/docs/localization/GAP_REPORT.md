# 12 语言本地化缺口清单

> 生成时间：2026-06-22 14:46 UTC
> 数据源：`Localizable.xcstrings`、`master.csv`、`Android/app/src/main/res/values-*/strings.xml`

## 摘要

| 语言 | iOS 空槽 | iOS 英文回退 | 待译(需处理) | Android 缺 key | Android 英文残留 |
|------|----------|--------------|--------------|----------------|------------------|
| zh-Hans (Simplified Chinese) | 0 | 9 | 2 | 5 | 10 |
| zh-Hant (Traditional Chinese) | 0 | 75 | 2 | 56 | 10 |
| ja (Japanese) | 0 | 77 | 2 | 56 | 9 |
| ko (Korean) | 0 | 80 | 2 | 56 | 9 |
| de (German) | 0 | 99 | 2 | 56 | 15 |
| fr (French) | 0 | 99 | 3 | 56 | 13 |
| es (Spanish) | 0 | 86 | 3 | 56 | 23 |
| pt (Portuguese) | 0 | 85 | 3 | 56 | 12 |
| it (Italian) | 0 | 89 | 2 | 56 | 20 |
| ru (Russian) | 0 | 76 | 2 | 56 | 24 |
| vi (Vietnamese) | 0 | 79 | 2 | 56 | 9 |
| th (Thai) | 0 | 85 | 7 | 0 | 0 |
| hi (Hindi) | 0 | 11 | 576 | 0 | 0 |
| bn (Bengali) | 0 | 3 | 576 | 0 | 0 |
| pa (Punjabi) | 0 | 44 | 576 | 0 | 0 |
| mr (Marathi) | 0 | 10 | 576 | 0 | 0 |
| ml (Malayalam) | 0 | 14 | 576 | 0 | 0 |
| ta (Tamil) | 0 | 11 | 576 | 0 | 0 |
| te (Telugu) | 0 | 183 | 576 | 0 | 0 |
| kn (Kannada) | 0 | 36 | 576 | 0 | 0 |
| gu (Gujarati) | 0 | 18 | 576 | 0 | 0 |
| or (Odia) | 0 | 172 | 576 | 0 | 0 |
| pl (Polish) | 0 | 17 | 576 | 0 | 0 |
| nl (Dutch) | 0 | 38 | 576 | 0 | 0 |
| cs (Czech) | 0 | 14 | 576 | 0 | 0 |
| hr (Croatian) | 0 | 19 | 576 | 0 | 0 |
| ro (Romanian) | 0 | 72 | 576 | 0 | 0 |
| sv (Swedish) | 0 | 24 | 576 | 0 | 0 |
| sk (Slovak) | 0 | 18 | 576 | 0 | 0 |
| sl (Slovenian) | 0 | 13 | 576 | 0 | 0 |
| uk (Ukrainian) | 0 | 8 | 576 | 0 | 0 |
| el (Greek) | 0 | 57 | 576 | 0 | 0 |
| hu (Hungarian) | 0 | 12 | 576 | 0 | 0 |
| da (Danish) | 0 | 32 | 576 | 0 | 0 |
| fi (Finnish) | 0 | 14 | 576 | 0 | 0 |
| nb (Norwegian Bokmål) | 0 | 31 | 576 | 0 | 0 |
| ca (Catalan) | 0 | 23 | 576 | 0 | 0 |
| tr (Turkish) | 0 | 12 | 576 | 0 | 0 |
| ms (Malay) | 0 | 26 | 576 | 0 | 0 |
| id (Indonesian) | 0 | 23 | 576 | 0 | 0 |

## 本次 LaoZhang 补全（master.csv）

已通过 `translate_master_csv.py --all` 批量写入 **~470** 条翻译，并同步至 iOS catalog 与 Android `values-*`。

第二轮补跑：
- `de/whatsNewPinchTitle` → 德语
- `es/filterVividCool|Warm` → 西班牙语
- `vi/privacyMask|privacyMosaic` → 越南语「Mô-xài」
- `it/*` 同形词（Audio、Backup 等）→ `--accept-identical`
- `fr` 超时/计数文案与英文同形（法语惯用）→ 手工确认

Android 专用 key（`translate_android_gaps.py --all`）：
- zh-Hant / ja / ko / vi：各 **~175** 条
- de / fr / pt / it：各 **~50–85** 条
- es / ru：各 **~106–115** 条
- zh-Hans：**36** 条
- 各语言现约 **312–314** / 314 keys（仅余 URL/符号类英文残留）

## 说明

- **iOS 空槽**：catalog 中该 locale 无 value
- **iOS 英文回退**：有 value 但与英文相同（运行时显示英文）
- **待译(需处理)**：排除品牌名、格式串、欧洲语言同形词后的真实缺口
- **Android 缺 key**：`values/strings.xml` 有而 `values-*` 无的 string name
- **Android 英文残留**：已翻译文件中 value 仍与英文 base 相同

---

## zh-Hans — Simplified Chinese

### iOS catalog
- 空槽：0
- 英文回退：9
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `backupStorageICloud`
- `Dark`
- `Light`
- `onboardingSlide1Title`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（402/406 keys）
- 缺 key：5
- 英文残留：10

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `onboarding_slide1_title`
- `settings_other_feedback_mail_emailaddress`

</details>

---

## zh-Hant — Traditional Chinese

### iOS catalog
- 空槽：0
- 英文回退：75
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `Dark`
- `Light`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：10

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `onboarding_slide1_title`
- `settings_other_feedback_mail_emailaddress`

</details>

---

## ja — Japanese

### iOS catalog
- 空槽：0
- 英文回退：77
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `Dark`
- `Light`
- `ok`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：9

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_other_feedback_mail_emailaddress`

</details>

---

## ko — Korean

### iOS catalog
- 空槽：0
- 英文回退：80
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `Dark`
- `Light`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：9

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_other_feedback_mail_emailaddress`

</details>

---

## de — German

### iOS catalog
- 空槽：0
- 英文回退：99
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `categoryApp`
- `cropOriginal`
- `Dark`
- `decoyPasswordStatus`
- `details`
- `filter`
- `filterAudio`
- `filterMono`
- `filterNoir`
- `filterOriginal`
- `filterPicker`
- `filterVideos`
- `horizontal`
- `Light`
- `nameField`
- `ok`
- `onboardingSlide1Title`
- `pause`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `tags`
- `tagsSection`
- `themeSystem`
- `version`
- `videoBadge`
- `videoPause`
- `videoSection`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：15

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `about_version`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `gallery_filter_videos`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_other_feedback_mail_emailaddress`
- `settings_other_feedback_title`
- `settings_security_timeout_one_minute`
- `video_player_pause`
- `view_photo_detail_title`

</details>

---

## fr — French

### iOS catalog
- 空槽：0
- 英文回退：99
- needs_review：0

<details><summary>英文回退 keys</summary>

- `albums`
- `appName`
- `audioBadge`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `backupStorageLocal`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `cropOriginal`
- `Dark`
- `filterAudio`
- `filterMono`
- `filterNoir`
- `filterOriginal`
- `filterPhotos`
- `footprintClusterCount`
- `horizontal`
- `Light`
- `mediaKindAudio`
- `mediaKindPhoto`
- `noteSection`
- `ok`
- `onboardingSlide1Title`
- `pause`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `timeoutFiveMinutes`
- `timeoutOneMinute`
- `timeoutTenMinutes`
- `timeoutTwoMinutes`
- `version`
- `videoPause`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 3 / 原始 3）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：13

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `gallery_albums_label`
- `gallery_filter_photos`
- `hide_app_status_visible`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_other_feedback_mail_emailaddress`
- `video_player_pause`

</details>

---

## es — Spanish

### iOS catalog
- 空槽：0
- 英文回退：86
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `backupStorageLocal`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `cropOriginal`
- `Dark`
- `filterAudio`
- `filterMono`
- `filterNoir`
- `filterOriginal`
- `horizontal`
- `Light`
- `mediaKindAudio`
- `no`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`

</details>

### master.csv 待译（需处理 3 / 原始 3）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：23

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `backup_restore_details_compatible`
- `biometric_unlock_hint_button`
- `common_try_again`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `gallery_albums_create_placeholder`
- `hide_app_status_visible`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `migration_initial_button`
- `news_changelog_url`
- `settings_gallery_start_page_title`
- `settings_other_feedback_mail_emailaddress`
- `sorting_field_added_to_album_label`
- `sorting_field_import_date_label`
- `sorting_field_last_modified`
- `sorting_field_size_label`
- `view_photo_detail_last_modified`
- `view_photo_detail_size_label`
- `view_photo_video_playback_speed`

</details>

---

## pt — Portuguese

### iOS catalog
- 空槽：0
- 英文回退：85
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backup`
- `backupStorageICloud`
- `backupStorageLocal`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `cropOriginal`
- `Dark`
- `decoyPasswordStatus`
- `filterMono`
- `filterNoir`
- `filterOriginal`
- `horizontal`
- `Light`
- `ok`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`

</details>

### master.csv 待译（需处理 3 / 原始 3）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：12

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_advanced_backup_title`
- `settings_app_design_title`
- `settings_other_feedback_mail_emailaddress`
- `settings_other_feedback_title`

</details>

---

## it — Italian

### iOS catalog
- 空槽：0
- 英文回退：89
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backup`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `categoryApp`
- `Dark`
- `filterAudio`
- `filterMono`
- `filterNoir`
- `Light`
- `mediaKindAudio`
- `mediaKindVideo`
- `no`
- `ok`
- `onboardingSlide1Title`
- `password`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `videoBadge`
- `videoSection`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：20

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `common_password`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_advanced_backup_title`
- `settings_gallery_start_page_title`
- `settings_other_feedback_mail_emailaddress`
- `settings_other_feedback_title`
- `sorting_field_added_to_album_label`
- `sorting_field_import_date_label`
- `sorting_field_last_modified`
- `sorting_field_size_label`
- `view_photo_detail_last_modified`
- `view_photo_detail_size_label`
- `view_photo_video_playback_speed`

</details>

---

## ru — Russian

### iOS catalog
- 空槽：0
- 英文回退：76
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `Dark`
- `Light`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：24

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `biometric_unlock_hint_button`
- `common_try_again`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `import_menu_new_files_description`
- `import_menu_new_files_title`
- `import_menu_restore_description`
- `import_menu_restore_title`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `migration_initial_button`
- `news_changelog_url`
- `settings_gallery_start_page_title`
- `settings_other_feedback_mail_emailaddress`
- `sorting_field_added_to_album_label`
- `sorting_field_import_date_label`
- `sorting_field_last_modified`
- `sorting_field_size_label`
- `view_photo_detail_last_modified`
- `view_photo_detail_size_label`
- `view_photo_video_playback_speed`

</details>

---

## vi — Vietnamese

### iOS catalog
- 空槽：0
- 英文回退：79
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `Dark`
- `Light`
- `mediaKindVideo`
- `onboardingSlide1Title`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `videoBadge`
- `videoSection`

</details>

### master.csv 待译（需处理 2 / 原始 2）

| key | en |
|-----|-----|
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |

### Android（350/406 keys）
- 缺 key：56
- 英文残留：9

<details><summary>缺 key 列表</summary>

- `burn_after_reading_expiry_minutes`
- `burn_after_reading_max_views`
- `burn_after_reading_summary`
- `burn_after_reading_title`
- `capture_camera_permission_required`
- `capture_ingest_failed`
- `capture_launch_failed`
- `capture_microphone_permission_required`
- `capture_no_camera_app`
- `capture_permission_settings`
- `private_transfer_actions`
- `private_transfer_checksum_failed`
- `private_transfer_complete`
- `private_transfer_connected`
- `private_transfer_connecting`
- `private_transfer_connection_timeout`
- `private_transfer_discovering`
- `private_transfer_fallback_qr`
- `private_transfer_how_to_title`
- `private_transfer_idle`
- `private_transfer_invalid_qr`
- `private_transfer_mode_native`
- `private_transfer_mode_webrtc`
- `private_transfer_native_connected`
- `private_transfer_no_files_selected`
- `private_transfer_pick_file`
- `private_transfer_preparing`
- `private_transfer_qr`
- `private_transfer_receive`
- `private_transfer_receive_scan_hint`
- `private_transfer_receive_step1`
- `private_transfer_receive_step2`
- `private_transfer_receive_step3`
- `private_transfer_receive_waiting_native`
- `private_transfer_received`
- `private_transfer_received_count`
- `private_transfer_receiving`
- `private_transfer_scan_answer`
- `private_transfer_scan_invite`
- `private_transfer_scan_qr`
- `private_transfer_select_peer`
- `private_transfer_select_vault`
- `private_transfer_selected_count`
- `private_transfer_send`
- `private_transfer_send_step1`
- `private_transfer_send_step2`
- `private_transfer_send_step3`
- `private_transfer_sending`
- `private_transfer_show_answer_qr`
- `private_transfer_show_offer_qr`
- `private_transfer_status`
- `private_transfer_stop`
- `private_transfer_summary`
- `private_transfer_title`
- `private_transfer_toolbar`
- `qr_scanner_camera_unavailable`

</details>

<details><summary>英文残留 key 列表</summary>

- `about_privacy_policy_url`
- `decoy_password_current_wrong`
- `decoy_password_removed`
- `intrusion_note_password_failed`
- `migration_error_report_body`
- `migration_error_report_chooser`
- `migration_error_report_subject`
- `news_changelog_url`
- `settings_other_feedback_mail_emailaddress`

</details>

---

## th — Thai

### iOS catalog
- 空槽：0
- 英文回退：85
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioHandleFineAdjustHint`
- `audioPreviewScrubHint`
- `audioPreviewSelectionRange`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioReplaceRangeTooShort`
- `audioReplaceRecordHint`
- `audioReplaceStart`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimHint`
- `audioTrimStart`
- `audioUndoEdit`
- `audioWaveformEditHint`
- `backupStorageICloud`
- `captureBurstCount`
- `captureBurstDone`
- `captureBurstHint`
- `captureVideoClipCount`
- `captureVideoSessionHint`
- `Dark`
- `deleteAlbumConfirmMessage`
- `Light`
- `onboardingSlide1Title`
- `paywallBenefitBackup`
- `paywallBenefitDecoy`
- `paywallBenefitEmergency`
- `paywallBenefitIntrusion`
- `privateTransferActions`
- `privateTransferBackgroundHint`
- `privateTransferChecksumFailed`
- `privateTransferComplete`
- `privateTransferConnected`
- `privateTransferConnecting`
- `privateTransferConnectionTimeout`
- `privateTransferDiscovering`
- `privateTransferExpiredQR`
- `privateTransferFallbackQR`
- `privateTransferHowToTitle`
- `privateTransferIdle`
- `privateTransferInvalidQR`
- `privateTransferModeNative`
- `privateTransferModeWebrtc`
- `privateTransferNativeConnected`
- `privateTransferNoFilesSelected`
- `privateTransferPickFile`
- `privateTransferPreparing`
- `privateTransferQRCode`
- `privateTransferQrFailed`
- `privateTransferReceive`
- `privateTransferReceived`
- `privateTransferReceivedCount`
- `privateTransferReceiveScanHint`
- `privateTransferReceiveStep1`
- `privateTransferReceiveStep2`
- `privateTransferReceiveStep3`
- `privateTransferReceiveWaitingNative`
- `privateTransferReceiving`
- `privateTransferScanAnswer`
- `privateTransferScanInvite`
- `privateTransferScanOfferQR`
- `privateTransferScanQR`
- `privateTransferSelectedCount`
- `privateTransferSelectPeer`
- `privateTransferSelectVault`
- `privateTransferSend`
- `privateTransferSenderHint`
- `privateTransferSending`
- `privateTransferSendStep1`
- `privateTransferSendStep2`
- `privateTransferSendStep3`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `privateTransferStatus`
- `privateTransferStop`
- `privateTransferSummary`
- `privateTransferTitle`
- `privateTransferToolbar`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`

</details>

### master.csv 待译（需处理 7 / 原始 7）

| key | en |
|-----|-----|
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `backupStorageICloud` | iCloud |
| `onboardingSlide1Title` | SecretSnap |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## hi — Hindi

### iOS catalog
- 空槽：0
- 英文回退：11
- needs_review：0

<details><summary>英文回退 keys</summary>

- `audioEditModeReplace`
- `audioTrimStart`
- `backupStorageICloud`
- `intrusionAlert`
- `privateTransferIdle`
- `skip`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## bn — Bengali

### iOS catalog
- 空槽：0
- 英文回退：3
- needs_review：0

<details><summary>英文回退 keys</summary>

- `assetTaskProgress`
- `backupStorageICloud`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## pa — Punjabi

### iOS catalog
- 空槽：0
- 英文回退：44
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustBlackPoint`
- `adjustTint`
- `appName`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioUndoEdit`
- `backupStorageICloud`
- `backupStorageLocal`
- `btnDeleteFromVault`
- `btnDeleteOriginals`
- `btnKeepOriginals`
- `chooseAudioExport`
- `complete`
- `cropOriginal`
- `currentTags`
- `deleteExactDuplicates`
- `deleteFromVaultTitle`
- `deleteOriginals`
- `editOverwriteOriginal`
- `exportToPhotosTitle`
- `filterSilvertone`
- `horizontal`
- `intrusionAlertDetail`
- `markup`
- `noPasswordProtection`
- `noteSection`
- `ok`
- `onboardingSlide1Title`
- `penTool`
- `privateTransferIdle`
- `privateTransferModeWebrtc`
- `recoveryAnswer`
- `recoveryAnswerPlaceholder`
- `recoverySetNewPassword`
- `restoreFailed`
- `shareImportPending`
- `skip`
- `timeoutNever`
- `trim`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## mr — Marathi

### iOS catalog
- 空槽：0
- 英文回退：10
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `assetTaskProgress`
- `backupStorageICloud`
- `categoryApp`
- `filterSilvertone`
- `intrusionAlert`
- `recoveryAnswer`
- `recoveryAnswerPlaceholder`
- `timeoutNever`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## ml — Malayalam

### iOS catalog
- 空槽：0
- 英文回退：14
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustTint`
- `appName`
- `assetTaskProgress`
- `backupStorageICloud`
- `cropOriginal`
- `filterSilvertone`
- `on`
- `onboardingSkip`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## ta — Tamil

### iOS catalog
- 空槽：0
- 英文回退：11
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustTint`
- `appName`
- `audioEditModeReplace`
- `backupStorageICloud`
- `btnKeepOriginals`
- `filterSilvertone`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## te — Telugu

### iOS catalog
- 空槽：0
- 英文回退：183
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjust`
- `adjustBlackPoint`
- `adjustBrightness`
- `adjustContrast`
- `adjustHighlights`
- `adjustTint`
- `allowScreenshotsSummary`
- `antiLeakShieldSummary`
- `appBackupsSection`
- `appName`
- `assetTaskImportSubtitle`
- `assetTaskImportTitle`
- `assetTaskProgress`
- `audioBadge`
- `audioEditModeReplace`
- `audioEditModeTrim`
- `audioReplaceEnd`
- `audioReplaceHint`
- `audioSelectionDuration`
- `audioTrimEnd`
- `audioTrimStart`
- `backup`
- `backupPasswordTitle`
- `backupSaved`
- `backupStorageICloud`
- `backupSummary`
- `backupToICloud`
- `biometricEnableReason`
- `biometricNotAvailable`
- `biometricSettingOpticID`
- `btnDeleteOriginals`
- `btnKeepInVault`
- `captureBurstDone`
- `captureRecordAudio`
- `captureVideoSessionHint`
- `chooseAudioExport`
- `chooseExportTitle`
- `complete`
- `contentValidityTitle`
- `coverPhoto`
- `coverPhotoPicker`
- `crop`
- `currentPassword`
- `currentTags`
- `decoyPasswordConfigured`
- `decoyPasswordConfirm`
- `decoyPasswordCurrent`
- `decoyPasswordSetSuccess`
- `decoyPasswordStatus`
- `deleteComplete`
- `deleteDuplicates`
- `deleteExact`
- `deleteExactDuplicates`
- `deleteFromVaultTitle`
- `deleteImported`
- `deleteOriginalNote`
- `deleteOriginals`
- `done`
- `editOverwriteOriginal`
- `emergencyLockEnable`
- `emergencyLockFlipTitle`
- `emergencyLockFooter`
- `eraserTool`
- `exportNoPermission`
- `exportResult`
- `exportShareSubtitle`
- `exportToPhotosTitle`
- `filterAudio`
- `filterDramaticCool`
- `filterDramaticWarm`
- `filterNoir`
- `filterSilvertone`
- `filterVividWarm`
- `flip`
- `footprintEmptyTitle`
- `galleryPlaceholder`
- `horizontal`
- `importCameraSubtitle`
- `importing`
- `importNewFilesDescription`
- `importRestoreTitle`
- `importVoiceSubtitle`
- `intrusionAlert`
- `intrusionAlertCameraRequiredMessage`
- `intrusionAlertDetail`
- `intrusionAlertEmptyTitle`
- `intrusionAlertHistory`
- `intrusionAlertTestSuccess`
- `invalidBackup`
- `invalidHeader`
- `keepInVault`
- `leakAttemptScreenshotMessage`
- `loading`
- `markup`
- `move`
- `moveAlbum`
- `noDuplicatesFound`
- `noPasswordProtection`
- `ok`
- `on`
- `onboardingSlide1Title`
- `onboardingSlide2Bullet3`
- `onboardingSlide3Bullet2`
- `onboardingSlide3Bullet3`
- `onboardingSlide4Bullet1`
- `onboardingSlide4Bullet2`
- `onboardingSlide5Bullet1`
- `onboardingSlide5Bullet2`
- `pause`
- `paywallBenefitBackup`
- `paywallBenefitDecoy`
- `paywallBenefitIntrusion`
- `paywallRestore`
- `paywallTitle`
- `photoPickerLoadFailedTitle`
- `photoPickerOpenSettings`
- `photoPickerRequestAccess`
- `pin`
- `privacyBlur`
- `privateTransferActions`
- `privateTransferPickFile`
- `privateTransferReceiveScanHint`
- `privateTransferReceiving`
- `privateTransferSelectPeer`
- `privateTransferShowAnswerQR`
- `privateTransferShowOfferQR`
- `recordingTitle`
- `recordingTooShort`
- `recoveryAnswer`
- `recoveryLockout`
- `recoveryNotConfigured`
- `recoveryNotConfiguredMessage`
- `recoveryNotConfiguredTitle`
- `recoveryQuestion`
- `recoveryRemoveConfirm`
- `recoveryRescueEmailConfigured`
- `recoveryRescueEmailOptional`
- `recoverySaveSuccess`
- `removeFromAlbum`
- `rename`
- `renameAlbumTitle`
- `resetVault`
- `resetVaultItemBackups`
- `restoreBackupSource`
- `restoreFailed`
- `restorePasswordMessage`
- `restoreProgressTitle`
- `restoreSourceICloud`
- `selectItems`
- `setAlbumCover`
- `settingsSubscriptionStatusLifetime`
- `settingsSubscriptionStatusWeekly`
- `setupModerate`
- `setupPasswordStrength`
- `setupTitle`
- `shareExtensionSentCount`
- `skip`
- `slideshow`
- `sortAsc`
- `sortDesc`
- `startPage`
- `timeoutImmediately`
- `timeoutNever`
- `totalFileSize`
- `trim`
- `tryAgain`
- `unlockTitle`
- `unpin`
- `unsupportedFileType`
- `unsupportedVersion`
- `version`
- `videoReplay`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `videoVolumeHint`
- `whatsNewPinchTitle`
- `backupInaccessible`
- `iCloudBackupDownloadTimedOut`
- `iCloudBackupSyncToggle`
- `quickActionShareAppTitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## kn — Kannada

### iOS catalog
- 空槽：0
- 英文回退：36
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustTint`
- `antiLeakShieldTitle`
- `appName`
- `audioEditModeTrim`
- `backupStorageICloud`
- `biometricSettingOpticID`
- `btnDeleteOriginals`
- `coverPhoto`
- `currentTags`
- `deleteDuplicates`
- `deleteExact`
- `deleteExactDuplicates`
- `deleteOriginals`
- `editOverwriteOriginal`
- `exportToPhotosTitle`
- `filterDramaticCool`
- `filterSilvertone`
- `importCompleteMessage`
- `importVoiceSubtitle`
- `noDuplicatesFound`
- `onboardingSlide1Title`
- `privacyBlur`
- `recoverySaveSuccess`
- `recoveryUpdate`
- `restoreSourceICloud`
- `setAlbumCover`
- `trim`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `iCloudBackupUnavailable`
- `iCloudBackupDownloadTimedOut`
- `iCloudBackupSyncToggle`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## gu — Gujarati

### iOS catalog
- 空槽：0
- 英文回退：18
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustTint`
- `albumName`
- `appName`
- `assetTaskProgress`
- `audioReplaceStart`
- `backupStorageICloud`
- `editSavedCopySuffix`
- `exportShareTitle`
- `filterSilvertone`
- `filterVivid`
- `markerTool`
- `onboardingSkip`
- `penTool`
- `photoPickerUntitledAlbum`
- `sortLastModified`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## or — Odia

### iOS catalog
- 空槽：0
- 英文回退：172
- needs_review：0

<details><summary>英文回退 keys</summary>

- `aborted`
- `adjustBrilliance`
- `adjustSaturation`
- `adjustTint`
- `albums`
- `albumSettings`
- `antiLeakShieldTitle`
- `appName`
- `assetTaskImportSubtitle`
- `assetTaskMinimizedDelete`
- `assetTaskPreparing`
- `audioBadge`
- `audioEditModeTrim`
- `audioTrimEnd`
- `audioTrimStart`
- `autoLock`
- `backup`
- `backupSaved`
- `backupStorageICloud`
- `backupToLocal`
- `biometricNotAvailable`
- `biometricSettingOpticID`
- `btnDeleteFromVault`
- `btnDeleteOriginals`
- `btnKeepOriginals`
- `captureVideoSessionHint`
- `categoryApp`
- `chooseExportTitle`
- `clear`
- `confirm`
- `coverPhoto`
- `createAlbumTitle`
- `crop`
- `cropOriginal`
- `currentTags`
- `decoyPassword`
- `decoyPasswordChange`
- `decoyPasswordSameAsPrimary`
- `decoyPasswordSet`
- `delete`
- `deleteBackupConfirm`
- `deleteComplete`
- `deleteConfirm`
- `deletedFromVaultCount`
- `deleteDuplicatesConfirmMessage`
- `deleteFromVaultMessage`
- `deleteImported`
- `deleteOriginalNote`
- `deleteOriginals`
- `emergencyLockFlipTitle`
- `eraserTool`
- `export`
- `exportNoPermission`
- `exportPartialResult`
- `exportResult`
- `exportResultTitle`
- `feedback`
- `filterAll`
- `filterAudio`
- `filterMono`
- `filterNoir`
- `filterPhotos`
- `filterSilvertone`
- `finished`
- `footprintGridEmpty`
- `galleryPlaceholder`
- `horizontal`
- `importActionWithCount`
- `importAudioSubtitle`
- `importAudioTitle`
- `importCancelled`
- `importCancelledCount`
- `importCompleteTitle`
- `importLabel`
- `importSuccessCount`
- `importSuccessOne`
- `importVoiceSubtitle`
- `intrusionAlert`
- `intrusionAlertAttemptNoPhoto`
- `intrusionAlertDetail`
- `intrusionAlertEmptyMessage`
- `intrusionAlertEmptyTitle`
- `intrusionAlertHistory`
- `intrusionAlertTestCapture`
- `invalidBackup`
- `invalidHeader`
- `leakAttemptScreenRecordingMessage`
- `leakAttemptScreenshotMessage`
- `leakAttemptScreenshotTitle`
- `Light`
- `lockStorefrontCTA`
- `markup`
- `mediaKindAudio`
- `more`
- `no`
- `noAppBackups`
- `noPasswordProtection`
- `off`
- `ok`
- `on`
- `onboardingSkip`
- `onboardingSlide1Title`
- `onboardingSlide2Bullet1`
- `onboardingSlide2Bullet3`
- `onboardingSlide2Title`
- `onboardingSlide4Title`
- `onboardingSlide5Bullet1`
- `paywallBenefitIntrusion`
- `paywallMostPopular`
- `paywallPerMonthImmediate`
- `paywallPrivacy`
- `paywallTerms`
- `photoPickerEmptyTitle`
- `photoPickerPermissionTitle`
- `photoPickerRequestAccess`
- `photoPickerTabPhotos`
- `pin`
- `privacyBlur`
- `privateTransferActions`
- `privateTransferExpiredQR`
- `privateTransferIdle`
- `privateTransferQRCode`
- `privateTransferSendStep3`
- `privateTransferStatus`
- `privateTransferStop`
- `recordingTooShort`
- `recoveryAnswer`
- `recoveryNotConfigured`
- `recoveryNotConfiguredTitle`
- `recoveryRemoveConfirm`
- `recoveryRescueEmailOptional`
- `rename`
- `renameAlbumTitle`
- `resetVaultClear`
- `resetVaultPasswordHint`
- `restoreFailed`
- `restorePasswordMessage`
- `restoreSourceICloud`
- `rotate`
- `rotateLeft`
- `rotateRight`
- `scanComplete`
- `screenCaptureAudioMutedNotice`
- `selectedCount`
- `selectImportDestinationTitle`
- `settingsRestoreSuccess`
- `settingsSubscriptionStatusLifetime`
- `setupEnterPassword`
- `setupMismatch`
- `setupModerate`
- `slideshow`
- `sortAsc`
- `sortSize`
- `startPage`
- `tags`
- `tagsPlaceholder`
- `tagsSection`
- `timeoutImmediately`
- `trim`
- `videoReplay`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `whatsNewExportFixesBody`
- `whatsNewExportFixesTitle`
- `whatsNewSubscriptionBody`
- `iCloudBackupUnavailable`
- `iCloudBackupDownloadTimedOut`
- `iCloudBackupSyncToggle`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## pl — Polish

### iOS catalog
- 空槽：0
- 英文回退：17
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `backupStorageICloud`
- `decoyPasswordStatus`
- `filterAudio`
- `filterMono`
- `filterSilvertone`
- `importActionWithCount`
- `importLabel`
- `intrusionAlertTestCapture`
- `mediaKindAudio`
- `ok`
- `onboardingSlide1Title`
- `privateTransferStatus`
- `selectImportDestinationTitle`
- `themeSystem`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## nl — Dutch

### iOS catalog
- 空槽：0
- 英文回退：38
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustContrast`
- `adjustTint`
- `albums`
- `antiLeakShieldTitle`
- `appName`
- `audioBadge`
- `audioEditModeTrim`
- `backupStorageICloud`
- `categoryApp`
- `decoyPasswordStatus`
- `details`
- `exactOnly`
- `filter`
- `filterAudio`
- `filterMono`
- `filterPicker`
- `filterSilvertone`
- `galleryPhotoCount`
- `markup`
- `mediaKindAudio`
- `mediaKindVideo`
- `ok`
- `onboardingSlide1Title`
- `paywallPeriodWeek`
- `paywallPricePerWeek`
- `penTool`
- `photoPickerAlbumCount`
- `pin`
- `privateTransferStatus`
- `privateTransferStop`
- `tags`
- `tagsSection`
- `trim`
- `videoBadge`
- `videoSection`
- `whatsNewExportFixesTitle`
- `quickActionShareAppMessage`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## cs — Czech

### iOS catalog
- 空槽：0
- 英文回退：14
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `backupStorageICloud`
- `biometricSettingOpticID`
- `export`
- `filterMono`
- `filterNoir`
- `importActionWithCount`
- `importLabel`
- `mediaKindVideo`
- `onboardingSlide1Title`
- `videoBadge`
- `videoSection`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## hr — Croatian

### iOS catalog
- 空槽：0
- 英文回退：19
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `backupStorageICloud`
- `cropOriginal`
- `decoyPasswordStatus`
- `filterAudio`
- `filterMono`
- `filterSilvertone`
- `horizontal`
- `mediaKindAudio`
- `mediaKindVideo`
- `onboardingSlide1Title`
- `privateTransferStatus`
- `recoveryResetPassword`
- `videoBadge`
- `videoSection`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## ro — Romanian

### iOS catalog
- 空槽：0
- 英文回退：72
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustBlackPoint`
- `adjustBrilliance`
- `albumSettings`
- `antiLeakShieldTitle`
- `appBackupsSection`
- `appName`
- `audioBadge`
- `audioEditModeTrim`
- `backupStorageICloud`
- `backupStorageLocal`
- `biometricSettingOpticID`
- `btnDeleteOriginals`
- `btnKeepOriginals`
- `categoryAdvancedSummary`
- `coverPhotoPicker`
- `cropOriginal`
- `currentTags`
- `deleteDuplicatesConfirmMessage`
- `deleteImported`
- `deleteSimilarDuplicates`
- `exactOnly`
- `exporting`
- `filterAudio`
- `filterSilvertone`
- `galleryPlaceholder`
- `importActionWithCount`
- `importLabel`
- `intrusionAlertDetail`
- `intrusionAlertNoFrontCamera`
- `invalidHeader`
- `keepOriginals`
- `leakAttemptScreenshotTitle`
- `mediaKindAudio`
- `noAppBackups`
- `noDuplicatesFound`
- `ok`
- `onboardingSlide1Title`
- `onboardingSlide3Bullet3`
- `paywallBenefitBackup`
- `paywallTry7DaysFree`
- `photoPickerEmptyTitle`
- `pin`
- `privacyBlur`
- `privateTransferActions`
- `privateTransferQRCode`
- `privateTransferReceiving`
- `privateTransferStop`
- `recoveryAnswer`
- `recoveryNotConfiguredTitle`
- `removeFromAlbum`
- `resetVaultPasswordHint`
- `restorePasswordMessage`
- `restoreSourceICloud`
- `selectImportDestinationTitle`
- `settingsSubscriptionStatusLifetime`
- `setupEnterPassword`
- `setupModerate`
- `skip`
- `slideshow`
- `sort`
- `sortAsc`
- `tags`
- `tagsSection`
- `trim`
- `videoReplay`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## sv — Swedish

### iOS catalog
- 空槽：0
- 英文回退：24
- needs_review：0

<details><summary>英文回退 keys</summary>

- `antiLeakShieldTitle`
- `appName`
- `audioEditModeTrim`
- `audioSelectionDuration`
- `backupStorageICloud`
- `categoryApp`
- `decoyPasswordStatus`
- `exportResult`
- `filterAll`
- `filterMono`
- `filterSilvertone`
- `intrusionAlertTestCapture`
- `mediaKindVideo`
- `ok`
- `onboardingSlide1Title`
- `privateTransferStatus`
- `themeSystem`
- `trim`
- `version`
- `videoBadge`
- `videoSection`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## sk — Slovak

### iOS catalog
- 空槽：0
- 英文回退：18
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `backupStorageICloud`
- `biometricSettingOpticID`
- `export`
- `exportResult`
- `filter`
- `filterMono`
- `filterPicker`
- `filterSilvertone`
- `importActionWithCount`
- `intrusionAlertTestCapture`
- `mediaKindVideo`
- `ok`
- `videoBadge`
- `videoSection`
- `whatsNewExportFixesTitle`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## sl — Slovenian

### iOS catalog
- 空槽：0
- 英文回退：13
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `backupStorageICloud`
- `biometricSettingOpticID`
- `cropOriginal`
- `filter`
- `filterMono`
- `filterPicker`
- `mediaKindVideo`
- `videoBadge`
- `videoSection`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## uk — Ukrainian

### iOS catalog
- 空槽：0
- 英文回退：8
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioEditModeReplace`
- `backupStorageICloud`
- `filterSilvertone`
- `onboardingSlide1Title`
- `timeoutNever`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## el — Greek

### iOS catalog
- 空槽：0
- 英文回退：57
- needs_review：0

<details><summary>英文回退 keys</summary>

- `antiLeakShieldTitle`
- `appBackupsSection`
- `appName`
- `audioBadge`
- `audioEditModeTrim`
- `audioTrimEnd`
- `backupSaved`
- `backupStorageICloud`
- `biometricSettingFaceID`
- `biometricSettingOpticID`
- `coverPhoto`
- `deleteDuplicatesConfirmMessage`
- `exportPartialResult`
- `filterAudio`
- `filterDramatic`
- `filterSilvertone`
- `filterVividCool`
- `importSuccessCount`
- `intrusionAlert`
- `intrusionAlertDetail`
- `intrusionAlertEmptyTitle`
- `intrusionAlertHistory`
- `mediaKindAudio`
- `noDuplicatesFound`
- `ok`
- `onboardingSlide1Title`
- `pause`
- `paywallBenefitIntrusion`
- `paywallMostPopular`
- `paywallTry7DaysFree`
- `photoPickerLoadFailedTitle`
- `privacyBlur`
- `privateTransferActions`
- `recoveryAnswer`
- `recoveryNotConfiguredTitle`
- `recoveryRescueEmailHint`
- `renameAlbumTitle`
- `restorePasswordMessage`
- `restoreSourceICloud`
- `settingsRestoreNotFound`
- `settingsSubscriptionStatusLifetime`
- `setupEnterPassword`
- `shootInfo`
- `slideshow`
- `startPage`
- `tags`
- `tagsSection`
- `trim`
- `unsupportedFileType`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `whatsNewPinchTitle`
- `quickActionShareAppTitle`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## hu — Hungarian

### iOS catalog
- 空槽：0
- 英文回退：12
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `backupStorageICloud`
- `export`
- `filterMono`
- `filterSilvertone`
- `flip`
- `importActionWithCount`
- `intrusionAlertDetail`
- `ok`
- `whatsNewExportFixesTitle`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## da — Danish

### iOS catalog
- 空槽：0
- 英文回退：32
- needs_review：0

<details><summary>英文回退 keys</summary>

- `albums`
- `appName`
- `audioEditModeTrim`
- `audioTrimStart`
- `backupStorageICloud`
- `categoryApp`
- `currentTags`
- `decoyPasswordStatus`
- `feedback`
- `filter`
- `filterMono`
- `filterSilvertone`
- `intrusionAlertTestCapture`
- `markup`
- `mediaKindVideo`
- `ok`
- `onboardingSlide1Title`
- `pause`
- `privateTransferSend`
- `privateTransferStatus`
- `privateTransferStop`
- `tags`
- `tagsSection`
- `themeSystem`
- `trim`
- `version`
- `videoBadge`
- `videoPause`
- `videoSection`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## fi — Finnish

### iOS catalog
- 空槽：0
- 英文回退：14
- needs_review：0

<details><summary>英文回退 keys</summary>

- `antiLeakShieldTitle`
- `appName`
- `backupStorageICloud`
- `filterMono`
- `intrusionAlertTestCapture`
- `mediaKindVideo`
- `ok`
- `onboardingSlide1Title`
- `timeoutNever`
- `videoBadge`
- `videoSection`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## nb — Norwegian Bokmål

### iOS catalog
- 空槽：0
- 英文回退：31
- needs_review：0

<details><summary>英文回退 keys</summary>

- `antiLeakShieldTitle`
- `appName`
- `audioEditModeTrim`
- `audioSelectionDuration`
- `audioTrimStart`
- `backupStorageICloud`
- `categoryApp`
- `cropOriginal`
- `decoyPasswordStatus`
- `exportShareSubtitle`
- `filterMono`
- `filterSilvertone`
- `intrusionAlertTestCapture`
- `lockStorefrontCTA`
- `mediaKindVideo`
- `ok`
- `onboardingSlide1Title`
- `pin`
- `privateTransferSend`
- `privateTransferStatus`
- `tags`
- `tagsSection`
- `themeSystem`
- `trim`
- `videoBadge`
- `videoPause`
- `videoSection`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## ca — Catalan

### iOS catalog
- 空槽：0
- 英文回退：23
- needs_review：0

<details><summary>英文回退 keys</summary>

- `adjustBlackPoint`
- `adjustContrast`
- `adjustTint`
- `appName`
- `backupStorageICloud`
- `backupStorageLocal`
- `categoryApp`
- `confirm`
- `exactOnly`
- `filterMono`
- `filterSilvertone`
- `importDeleteWarning`
- `no`
- `onboardingSlide1Title`
- `privacyMask`
- `privacyMosaic`
- `privateTransferModeWebrtc`
- `recoveryAnswerPlaceholder`
- `tagsPlaceholder`
- `videoReplay`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`
- `contentValidityPermanent`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## tr — Turkish

### iOS catalog
- 空槽：0
- 英文回退：12
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `backupStorageICloud`
- `filterMono`
- `filterSilvertone`
- `mediaKindVideo`
- `onboardingSlide1Title`
- `videoBadge`
- `videoSection`
- `videoSpeed10`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## ms — Malay

### iOS catalog
- 空槽：0
- 英文回退：26
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `backupStorageICloud`
- `decoyPasswordStatus`
- `filterAudio`
- `filterDramaticCool`
- `filterDramaticWarm`
- `filterMono`
- `filterSilvertone`
- `filterVividCool`
- `importActionWithCount`
- `importLabel`
- `mediaKindAudio`
- `mediaKindVideo`
- `ok`
- `penTool`
- `pin`
- `privateTransferStatus`
- `videoBadge`
- `videoSection`
- `videoSpeed05`
- `videoSpeed10`
- `videoSpeed15`
- `videoSpeed20`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## id — Indonesian

### iOS catalog
- 空槽：0
- 英文回退：23
- needs_review：0

<details><summary>英文回退 keys</summary>

- `appName`
- `audioBadge`
- `backupStorageICloud`
- `decoyPasswordStatus`
- `filter`
- `filterAudio`
- `filterDramaticCool`
- `filterDramaticWarm`
- `filterMono`
- `filterSilvertone`
- `horizontal`
- `markup`
- `mediaKindAudio`
- `mediaKindVideo`
- `ok`
- `onboardingSlide1Title`
- `pin`
- `privateTransferModeWebrtc`
- `privateTransferStatus`
- `videoBadge`
- `videoSection`
- `quickActionDataLossWarningSubtitle`
- `quickActionShareAppMessage`

</details>

### master.csv 待译（需处理 576 / 原始 576）

| key | en |
|-----|-----|
| `abort` | Abort |
| `aborted` | Aborted |
| `about` | About SecretSnap |
| `aboutTagline` | A private space for your photos and videos. |
| `accessibilityHidePassword` | Hide password |
| `accessibilityShowPassword` | Show password |
| `addNote` | Add Note |
| `addToAlbum` | Add to Album |
| `adjust` | Adjust |
| `adjustBlackPoint` | Black Point |
| `adjustBrightness` | Brightness |
| `adjustBrilliance` | Brilliance |
| `adjustContrast` | Contrast |
| `adjustExposure` | Exposure |
| `adjustHighlights` | Highlights |
| `adjustShadows` | Shadows |
| `adjustTint` | Tint |
| `adjustWarmth` | Warmth |
| `albumName` | Album Name |
| `albumSettings` | Album Settings |
| `albumsPlaceholder` | Create your first album |
| `allFiles` | All Files |
| `allowScreenshots` | Allow Screenshots |
| `allowScreenshotsSummary` | Allow screenshots in the app switcher. Restart required after changing. |
| `antiLeakShieldTitle` | Anti-Leak Shield |
| `antiLeakShieldSummary` | Block screenshots screen recording and hide content in the app switcher. |
| `appBackupsSection` | App Backups (%lld) |
| `appearance` | Appearance |
| `areYouSure` | Are you sure you want to continue? |
| `assetTaskDeleteSubtitle` | Securely removing assets from your vault… |
| `assetTaskDeleteTitle` | Removing Assets |
| `assetTaskExportSubtitle` | Decrypting and preparing your export… |
| `assetTaskExportTitle` | Secure Export |
| `assetTaskFailedTitle` | Task Could Not Complete |
| `assetTaskImportSubtitle` | Encrypting and securing your imports… |
| `assetTaskImportTitle` | Secure Import |
| `assetTaskMinimize` | Minimize |
| `assetTaskMinimizedDelete` | Removing… |
| `assetTaskMinimizedExport` | Exporting… |
| `assetTaskMinimizedImport` | Importing… |
| `assetTaskPreparing` | Preparing secure workspace… |
| `assetTaskProgress` | %1$lld of %2$lld |
| `autoLock` | Auto-Lock |
| `backupFailed` | Backup failed: %@ |
| `backupLocation` | Location: On My iPhone › SecretSnap › Backups › %@ |
| `backupPasswordMessage` | Your backup will be encrypted with this password. Keep it safe — you'll need … |
| `backupPasswordTitle` | Backup Password |
| `backupSaved` | Backup saved |
| `backupSummary` | Create an encrypted backup of your vault |
| `basicInfo` | Basic Info |
| `biometricCancel` | Cancel |
| `biometricEnableReason` | Verify your identity to enable Face ID / Touch ID unlock |
| `biometricNotAvailable` | Biometric unlock is not available on this device |
| `biometricSettingFaceID` | Face ID Unlock |
| `biometricSettingOpticID` | Optic ID Unlock |
| `biometricSettingTouchID` | Touch ID Unlock |
| `biometricUnlock` | Unlock with Biometrics |
| `biometricUnlockFaceID` | Unlock with Face ID |
| `biometricUnlockOpticID` | Unlock with Optic ID |
| `biometricUnlockSetting` | Biometric Unlock |
| `biometricUnlockTouchID` | Unlock with Touch ID |
| `btnDeleteFromVault` | Delete From Vault |
| `btnDeleteOriginals` | Delete Originals |
| `btnKeepInVault` | Keep in Vault |
| `btnKeepOriginals` | Keep Originals |
| `cameraMake` | Camera Make |
| `cameraModel` | Camera Model |
| `cameraUnavailable` | No camera is available on this device (e.g. Simulator), so capture is disabled. |
| `cameraUnavailableTitle` | Camera Unavailable |
| `cancel` | Cancel |
| `cannotUndo` | This cannot be undone. |
| `captureTime` | Capture Time |
| `categoryAdvanced` | Advanced |
| `categoryAdvancedSummary` | Proceed with caution |
| `categoryOther` | Other |
| `categorySecurity` | Security |
| `changePassword` | Change Password |
| `chooseAudioExport` | Choose where to export the audio file |
| `chooseBackup` | Choose Backup |
| `chooseExportMessage` | Photos and videos save to Photos; audio can be shared to other apps (Files, A… |
| `chooseExportTitle` | Choose Export Method |
| `clear` | Clear |
| `close` | Close |
| `complete` | Done |
| `confirm` | Confirm |
| `continue` | Continue |
| `coordinates` | Coordinates |
| `coverPhoto` | Cover Photo |
| `coverPhotoPicker` | Choose Cover |
| `create` | Create |
| `createAlbumPlaceholder` | e.g. Travel |
| `createAlbumTitle` | New Album |
| `crop` | Crop |
| `cropFree` | Free |
| `cropHint` | Pinch to zoom and drag to adjust framing |
| `cropSquare` | Square |
| `currentPassword` | Current password |
| `currentTags` | Current Tags |
| `decoyPassword` | Decoy Password |
| `decoyPasswordChange` | Change Decoy Password |
| `decoyPasswordConfigured` | Configured |
| `decoyPasswordConfirm` | Confirm decoy password |
| `decoyPasswordCurrent` | Current decoy password |
| `decoyPasswordEnter` | Enter decoy password |
| `decoyPasswordMismatch` | Passwords do not match. |
| `decoyPasswordNew` | New decoy password |
| `decoyPasswordNotConfigured` | Not set |
| `decoyPasswordRemove` | Remove Decoy Password |
| `decoyPasswordRemoveConfirm` | This deletes the fake vault and all photos stored in it. Your real vault is n… |
| `decoyPasswordSameAsPrimary` | Decoy password must be different from your real password. |
| `decoyPasswordSet` | Set Decoy Password |
| `decoyPasswordSetSuccess` | Decoy password saved. Add harmless photos to the fake vault so it looks natural. |
| `decoyPasswordSummary` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `delete` | Delete |
| `deleteAlbum` | Delete Album |
| `deleteAlbumConfirmMessage` | Delete album "%@"?Photos and videos inside stay in All Files. |
| `deleteBackup` | Delete Backup |
| `deleteBackupConfirm` | Permanently delete “%@” from this device.\n%@ |
| `deleteComplete` | Delete Complete |
| `deleteConfirm` | Delete |
| `deleteDuplicates` | Delete Duplicates |
| `deleteDuplicatesConfirmMessage` | Permanently delete %lld duplicate photos. |
| `deleteExact` | Delete Duplicates |
| `deleteExactDuplicates` | Delete Exact Duplicates |
| `deleteExported` | Delete from vault after export |
| `deleteExportedSummary` | Remove items from the vault after exporting to Photos |
| `deleteFileConfirm` | Delete this file? This cannot be undone. |
| `deleteFromVault` | Delete from Vault |
| `deleteFromVaultMessage` | Permanently delete %lld files from your vault. |
| `deleteFromVaultTitle` | Delete from vault |
| `deleteImported` | Delete originals after import |
| `deleteImportedSummary` | Remove originals from Photos after import completes |
| `deleteItemsCount` | Delete %lld items |
| `deleteMediaConfirm` | Delete this %@? This cannot be undone. |
| `deleteOriginalNote` | Deleting originals requires system confirmation |
| `deleteOriginals` | Delete Originals |
| `deleteRecord` | Delete Record |
| `deleteRecordConfirm` | Permanently delete this intrusion record and its photo. |
| `deleteSimilar` | Delete Similar |
| `deleteSimilarDuplicates` | Delete Similar Photos |
| `deletedFromPhotosCount` | %lld items removed from Photos |
| `deletedFromVaultCount` | %lld items removed from SecretSnap |
| `deleting` | Deleting… |
| `deselectAll` | Deselect All |
| `done` | Done |
| `duplicatesDeleted` | Deleted %lld %@ |
| `edit` | Edit |
| `editOverwriteOriginal` | Overwrite Original |
| `editSaveAsNew` | Save as New |
| `editSaveFailed` | Could not save your edits. Please try again. |
| `editSaveTitle` | Save Edits |
| `editSavedCopySuffix` | Edited |
| `editSaving` | Saving… |
| `editUnsupported` | This file type cannot be edited |
| `emergencyLock` | Emergency Lock |
| `emergencyLockDescription` | Place your phone face-down and the app locks instantly to keep others from vi… |
| `emergencyLockEnable` | Enable Emergency Lock |
| `emergencyLockFlipTitle` | Flip to Lock |
| `emergencyLockFooter` | Triggers when the screen faces down on a flat surface. Requires a motion sensor. |
| `emergencyLockUnavailable` | This device has no motion sensor, so Emergency Lock is unavailable. |
| `encryptionFailed` | Encryption failed |
| `eraserTool` | Eraser |
| `error` | Something went wrong. Please try again. |
| `exactDuplicatesHint` | exact duplicate photos |
| `exactDuplicatesResult` | duplicate photos |
| `exactOnly` | Exact duplicates only |
| `export` | Export |
| `exportCompleteMessage` | Saved to Photos. Delete these %lld originals from SecretSnap?Only the Photos … |
| `exportCompleteTitle` | Export Completed |
| `exportFailedRetry` | Export failed. Please try again. |
| `exportNoPermission` | No permission to save to Photos. Allow full access in Settings › SecretSnap ›… |
| `exportPartialResult` | %lld succeeded, %lld failed |
| `exportResult` | Export Result |
| `exportResultTitle` | Export Result |
| `exportSavedToPhotos` | Saved to Photos successfully |
| `exportShareSubtitle` | Send via the system share sheet to other apps |
| `exportShareTitle` | Share / Save to Files |
| `exportToPhotosSubtitle` | Photos and videos go to Photos; audio still uses Share |
| `exportToPhotosTitle` | Save to Photos |
| `exporting` | Exporting… |
| `extensionKeptHint` | The extension will be kept automatically. |
| `feedback` | Send Feedback |
| `fileCount` | File Count |
| `fileName` | File Name |
| `fileNameSection` | File Name |
| `fileSize` | File Size |
| `fileType` | File Type |
| `files` | files? |
| `filesShortcut` | Files |
| `filterAll` | All |
| `filterDramatic` | Dramatic |
| `filterDramaticCool` | Dramatic Cool |
| `filterDramaticWarm` | Dramatic Warm |
| `filterSilvertone` | Silvertone |
| `filterVivid` | Vivid |
| `filterVividCool` | Vivid Cool |
| `filterVividWarm` | Vivid Warm |
| `findSimilar` | Find visually similar photos |
| `finished` | Finished |
| `flip` | Flip |
| `footprintEmptyMessage` | Import photos with location metadata to see them on the map. |
| `footprintEmptyTitle` | No Footprints Yet |
| `footprintGridEmpty` | No photos in this area |
| `footprintLoading` | Loading footprints… |
| `footprintLocationTitle` | Location |
| `footprintTitle` | Footprints |
| `galleryPhotoCount` | %lld items |
| `galleryPlaceholder` | No files in your vault yet |
| `importActionWithCount` | Import (%lld) |
| `importAudioSubtitle` | Supports MP3, WAV, FLAC, and more |
| `importAudioTitle` | Import Audio from Files |
| `importCameraSubtitle` | Capture with the camera and save directly to your vault |
| `importCancelled` | Cancelled |
| `importCancelledCount` | Cancelled — imported %lld items |
| `importCompleteMessage` | Delete these %lld originals from Photos?The system will ask you to confirm de… |
| `importCompleteTitle` | Import Completed |
| `importDate` | Import Date |
| `importDeleteWarning` | Originals will be deleted after import |
| `importFailedRetry` | Import failed. Please try again. |
| `importFromFiles` | Import from Files |
| `importGeneralSubtitle` | Import images, videos, or audio from the Files app |
| `importLabel` | Import |
| `importNewFilesDescription` | Import photos and videos from your library. |
| `importNewFilesTitle` | Import New Files |
| `importPartialResult` | %lld succeeded, %lld failed |
| `importRestoreDescription` | Restore from a SecretSnap backup. Files merge into your existing vault. |
| `importRestoreTitle` | Restore Backup |
| `importSuccessCount` | Imported %lld items |
| `importSuccessOne` | Imported 1 item |
| `importVoiceSubtitle` | Record voice memos and save to your vault |
| `importing` | Importing files |
| `leakAttemptScreenshotTitle` | Screenshot Blocked |
| `leakAttemptScreenshotMessage` | A screenshot was detected. The vault has been locked to protect your private … |
| `leakAttemptScreenRecordingTitle` | Screen Recording Blocked |
| `leakAttemptScreenRecordingMessage` | Screen recording was detected. The vault has been locked to protect your priv… |
| `intrusionAlert` | Intrusion Alert |
| `intrusionAlertAttempt` | Wrong password attempt |
| `intrusionAlertAttemptNoPhoto` | Wrong password (no photo) |
| `intrusionAlertCameraRequiredMessage` | Allow camera access in Settings › SecretSnap › Camera to enable Intrusion Alert. |
| `intrusionAlertCameraRequiredTitle` | Camera Access Required |
| `intrusionAlertClearAll` | Clear All |
| `intrusionAlertClearAllConfirm` | Are you sure you want to delete all intrusion logs and photos? This action ca… |
| `intrusionAlertDescription` | When someone enters the wrong password, we log the time and capture a photo w… |
| `intrusionAlertDetail` | Intrusion Detail |
| `intrusionAlertEmptyMessage` | Wrong unlock attempts will appear here once Intrusion Alert is enabled. |
| `intrusionAlertEmptyTitle` | No intrusion records |
| `intrusionAlertEnable` | Enable Intrusion Alert |
| `intrusionAlertFooter` | Camera access is required. Photos stay on-device only. Test capture below aft… |
| `intrusionAlertHistory` | Intrusion History |
| `intrusionAlertNoFrontCamera` | No front camera — wrong-password attempts are logged without photos. |
| `intrusionAlertPhotoUnavailable` | No photo available |
| `intrusionAlertPhotoUnavailableHint` | The wrong-password attempt was logged, but the camera could not capture a pho… |
| `intrusionAlertTestCapture` | Test Capture |
| `intrusionAlertTestFailed` | Test failed: attempt was logged but no photo was captured. Check camera permi… |
| `intrusionAlertTestSuccess` | Test succeeded: an intrusion record with photo was saved. |
| `intrusionAlertTime` | Time |
| `intrusionAlertWhatTitle` | What is Intrusion Alert? |
| `invalidBackup` | Invalid backup file |
| `backupInaccessible` | Unable to read the selected backup. Pick it again from iCloud or Files. |
| `iCloudBackupUnavailable` | iCloud backup is unavailable. Local backups still work. |
| `iCloudBackupDownloadTimedOut` | iCloud backup download timed out. Try again on Wi‑Fi. |
| `backupStorageICloud` | iCloud |
| `backupStorageLocal` | Local |
| `backupStillSyncing` | This backup is still downloading from iCloud. Connect to Wi‑Fi and try again. |
| `backupLocalFileMissing` | This local backup is no longer on your device. Switch to iCloud backups or im… |
| `backupChooseDestination` | Choose backup destination |
| `backupToLocal` | Backup to Local |
| `backupToICloud` | Backup to iCloud |
| `backupToLocalSummary` | Saved locally on this device only (not synced to iCloud) |
| `backupToICloudSummary` | Saved in your private iCloud container |
| `restoreBackupSource` | Backup source |
| `restoreSourceLocal` | Local Backups |
| `restoreSourceICloud` | iCloud Backups |
| `backupDownloading` | Downloading… |
| `backupWaitingToDownload` | Waiting to download… |
| `restoreImportHint` | Import a backup from another app or location. This is not a file browser. |
| `iCloudBackupSyncToggle` | iCloud backup sync |
| `iCloudBackupSyncHint` | Optional. Copies encrypted backups to your private iCloud container for reins… |
| `invalidHeader` | Invalid file header |
| `invalidPassword` | Incorrect password |
| `keepInVault` | Keep in Vault |
| `keepOriginals` | Keep Originals |
| `keyDerivationFailed` | Key derivation failed |
| `lastModified` | Last Modified |
| `loading` | Loading… |
| `location` | Location |
| `lockStorefrontCTA` | Start 7-Day Free Trial |
| `lockStorefrontSubtitle` | Start your 7-day free trial to unlock military-grade local encryption, auto b… |
| `lockStorefrontTitle` | Your Private Vault is Locked |
| `markupDrawHint` | Draw on the photo with your finger or Apple Pencil |
| `markupEraseHint` | Paint to erase markup |
| `more` | More |
| `move` | Move |
| `moveAlbum` | Move Album |
| `moveTo` | Move to |
| `newAlbum` | New Album |
| `noAppBackups` | No backups yet. Create one from the backup screen first. |
| `noDuplicatesFound` | No %@ found to clean up. |
| `noPasswordProtection` | No password protection set |
| `off` | Off |
| `on` | On |
| `onboardingFinish` | Get Started |
| `onboardingNext` | Next |
| `onboardingSkip` | Skip |
| `onboardingSlide1Bullet1` | Your private photo, video & audio vault |
| `onboardingSlide1Bullet2` | Photos, videos & recordings encrypted on device |
| `onboardingSlide1Bullet3` | Fully isolated from the system gallery |
| `onboardingSlide1Subtitle` | A safe place for your private content. |
| `onboardingSlide1Title` | SecretSnap |
| `onboardingSlide2Bullet1` | Password stays on your device only |
| `onboardingSlide2Bullet2` | Files encrypted into your vault |
| `onboardingSlide2Bullet3` | No automatic cloud upload — you stay in control |
| `onboardingSlide2Title` | Local encryption |
| `onboardingSlide3Bullet1` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Bullet2` | Emergency lock: flip phone to lock instantly |
| `onboardingSlide3Bullet3` | Intrusion alerts log wrong password attempts |
| `onboardingSlide3Bullet4` | Face ID / Touch ID for quick unlock |
| `onboardingSlide3Subtitle` | Unlock quickly and protect your vault from intruders. |
| `onboardingSlide3Title` | Quick unlock |
| `onboardingSlide4Bullet1` | Set expiry on photos, videos & recordings you capture in the app |
| `onboardingSlide4Bullet2` | Expired content is automatically destroyed |
| `onboardingSlide4Bullet3` | Applies on every device — even if someone restored your encrypted backup with… |
| `onboardingSlide4Title` | Expiry protection |
| `onboardingSlide5Bullet1` | In-app sharing is fully disabled — content cannot be sent to other apps |
| `onboardingSlide5Bullet2` | Encrypted zip backup via iCloud is the only export path (Pro) |
| `onboardingSlide5Bullet3` | Built-in anti-screenshot and screen-recording shield |
| `onboardingSlide5Title` | Backup & leak barriers |
| `openInFiles` | Open in Files |
| `originalsNotDeleted` | Originals were not deleted (cancelled or permission denied) |
| `originalsNotFoundInPhotos` | Could not locate originals in Photos. Please delete them manually in the Phot… |
| `paywallAnnual` | Annual |
| `paywallBilledImmediately` | Billed immediately |
| `paywallBenefitBackup` | Encrypted backup & restore |
| `paywallBenefitDecoy` | Decoy password vault |
| `paywallBenefitEmergency` | Emergency flip-to-lock |
| `paywallBenefitIntrusion` | Intrusion capture & alerts |
| `paywallLegalNotice` | Payment will be charged to your Apple ID. Subscriptions auto-renew unless can… |
| `paywallLifetime` | Lifetime |
| `paywallMonthly` | Monthly |
| `paywallMostPopular` | Most Popular |
| `paywallOneTime` | one-time purchase |
| `paywallPerMonthImmediate` | /month · billed immediately |
| `paywallPerWeekImmediate` | /week · billed immediately |
| `paywallPerYear` | /year |
| `paywallPeriodDay` | %d days |
| `paywallPeriodMonth` | month |
| `paywallPeriodWeek` | week |
| `paywallPeriodYear` | year |
| `paywallPricePerMonth` | %@ / month |
| `paywallPricePerWeek` | %@ / week |
| `paywallPricePerYear` | %@ / year |
| `paywallPrivacy` | Privacy Policy |
| `paywallRestore` | Restore Purchase |
| `paywallSave65` | Save 65% |
| `paywallSubtitle` | Military-grade local encryption. Zero cloud. Zero leaks. |
| `paywallTerms` | Terms of Service |
| `paywallTitle` | Unlock Your Private Vault |
| `paywallTry7DaysFree` | Try 7 Days For Free |
| `paywallWeekly` | Weekly |
| `penTool` | Pen |
| `photoPickerAlbumCount` | %lld items |
| `photoPickerEmptyMessage` | No photos or videos were found in this library view. |
| `photoPickerEmptyTitle` | No Media |
| `photoPickerLoadFailedMessage` | Could not load your photo library. Please try again. |
| `photoPickerLoadFailedTitle` | Load Failed |
| `photoPickerOpenSettings` | Open Settings |
| `photoPickerPermissionMessage` | SecretSnap needs access to your photo library to import photos and videos. |
| `photoPickerPermissionTitle` | Photo Access Required |
| `photoPickerRequestAccess` | Allow Access |
| `photoPickerSelectedCount` | %lld selected |
| `photoPickerTabCollections` | Collections |
| `photoPickerUntitledAlbum` | Untitled Album |
| `photosExported` | Photos Exported |
| `pickZipFromFiles` | Import from Files… |
| `play` | Play |
| `playbackSpeed` | Playback Speed |
| `preparing` | Preparing… |
| `privacyBlur` | Blur |
| `privacyDrawHint` | Drag to mask sensitive areas |
| `recordAudio` | Record Audio |
| `recordingDone` | Recording complete — tap Save |
| `recordingFailed` | Could not start recording: %@ |
| `recordingFileName` | Recording %@.m4a |
| `recordingInProgress` | Recording… |
| `recordingTapStart` | Tap to start recording |
| `recordingTitle` | Record Audio |
| `recordingTooShort` | Recording is too short. Please try again. |
| `recoveryAnswer` | Answer |
| `recoveryAnswerPlaceholder` | Your answer |
| `recoveryAnswerRequired` | Please enter an answer. |
| `recoveryConfirmAnswer` | Confirm answer |
| `recoveryCustomQuestionPlaceholder` | Write your own question |
| `recoveryForgotPassword` | Forgot Password |
| `recoveryLockout` | Too many failed attempts. Try again in %lld minute(s). |
| `recoveryNotConfigured` | Password recovery is not configured. |
| `recoveryNotConfiguredMessage` | Set up a security question in Settings while you are signed in. Without it, f… |
| `recoveryNotConfiguredTitle` | No Recovery Set Up |
| `recoveryQuestion` | Security Question |
| `recoveryQuestionBirthCity` | What city were you born in? |
| `recoveryQuestionCustom` | Custom question |
| `recoveryQuestionElementaryTeacher` | What was your elementary school teacher's name? |
| `recoveryQuestionFirstPet` | What was your first pet's name? |
| `recoveryQuestionMotherMaiden` | What is your mother's maiden name? |
| `recoveryQuestionRequired` | Please choose or enter a security question. |
| `recoveryRemove` | Remove Recovery |
| `recoveryRemoveConfirm` | You will no longer be able to reset your password with security questions. Yo… |
| `recoveryRescueEmailConfigured` | A recovery email hint is saved on this device (not shown for privacy). |
| `recoveryRescueEmailHint` | Stored locally as a hash only. SecretSnap never sends email — this is a perso… |
| `recoveryRescueEmailOptional` | Recovery Email (Optional) |
| `recoveryResetPassword` | Reset Password |
| `recoverySave` | Save Recovery Settings |
| `recoverySaveSuccess` | Password recovery settings saved. |
| `recoverySecurityWarning` | SecretSnap uses local encryption only. Recovery data stays on this device. If… |
| `recoverySetNewPassword` | Set New Password |
| `recoveryTemporarilyLocked` | Too Many Attempts |
| `recoveryTitle` | Password Recovery |
| `recoveryUpdate` | Update Recovery Settings |
| `recoveryWrongAnswer` | Incorrect answer. Please try again. |
| `remove` | Remove |
| `removeFromAlbum` | Remove from Album |
| `removedFromAlbumCount` | %lld items removed from album |
| `rename` | Rename |
| `renameAlbumTitle` | Rename Album |
| `resetConfirm` | This cannot be undone. All photos, albums, passwords, and settings will be er… |
| `resetVault` | Reset Vault |
| `resetVaultClear` | Erase & Reset |
| `resetVaultFooter` | You will need to set a new password, as if installing for the first time. Bac… |
| `resetVaultItemAlbums` | All albums, tags, and notes |
| `resetVaultItemBackups` | In-app backup list (.zip files on device must be deleted manually) |
| `resetVaultItemMedia` | All photos, videos, and audio |
| `resetVaultItemPreferences` | All preferences (restored to defaults) |
| `resetVaultItemSecurity` | Password and Face ID unlock settings |
| `resetVaultPasswordHint` | Enter your current password to verify. All data will be erased immediately af… |
| `resetVaultSummary` | Permanently erase all data and set a new password |
| `resetVaultTitle` | Reset Vault |
| `resetVaultUnderstand` | I understand, continue |
| `resetVaultWillDelete` | Reset will permanently erase everything in your vault: |
| `resolution` | Resolution |
| `restoreBackup` | Restore Backup |
| `restoreFailed` | Restore failed: %@ |
| `restorePasswordMessage` | Enter the password used when creating the backup. Restore merges into your cu… |
| `restorePasswordTitle` | Restore Password |
| `restoreProgressTitle` | Restoring Backup |
| `restoreSuccess` | Restore completed successfully |
| `revert` | Revert |
| `rotate` | Rotate |
| `rotateLeft` | Rotate Left |
| `rotateRight` | Rotate Right |
| `save` | Save |
| `scanComplete` | Scan Complete |
| `scanningExact` | Searching for duplicate photos |
| `scanningSimilar` | Searching for similar photos |
| `search` | Search |
| `searching` | Searching… |
| `select` | Select |
| `selectAlbumTitle` | Choose Album |
| `selectAll` | Select All |
| `selectAllDuplicates` | Select all duplicates |
| `selectImportDestinationHint` | Choose an album before importing so files stay organized and originals can be… |
| `selectImportDestinationTitle` | Import Destination |
| `selectItems` | Select Items |
| `selectedCount` | Selected |
| `selectedCountFormat` | %d selected |
| `sessionRequired` | Unlock the vault first |
| `setAlbumCover` | Set as Album Cover |
| `settings` | Settings |
| `settingsManageSubscription` | Manage Subscription |
| `settingsRestoreNotFound` | No active subscription was found for this Apple ID. |
| `settingsRestoreSuccess` | Your subscription has been restored. |
| `settingsSubscriptionActive` | Active |
| `settingsSubscriptionStatusLifetime` | Lifetime access |
| `settingsSubscriptionStatusAnnual` | Annual plan |
| `settingsSubscriptionStatusMonthly` | Monthly plan |
| `settingsSubscriptionStatusWeekly` | Weekly plan |
| `settingsSubscriptionInactive` | Not subscribed |
| `settingsSubscriptionSummary` | Unlock backup, decoy password, intrusion alerts, emergency lock, and all prem… |
| `settingsUpgradePlan` | Upgrade to Pro |
| `settingsAppLanguageTitle` | Language |
| `settingsAppLanguageSummary` | App display language |
| `contentValidityTitle` | Content validity |
| `contentValiditySummary` | Photos, videos, and recordings captured in SecretSnap will be permanently del… |
| `contentValidityDaysLabel` | Valid for |
| `contentValidityDaysFormat` | %d days |
| `contentValidityMaxDays` | Maximum 720 days |
| `contentValidityConfirm` | Continue to capture |
| `captureTakePhoto` | Take Photo |
| `captureTakeVideo` | Record Video |
| `captureRecordAudio` | Record Audio |
| `captureAddMenu` | Add capture |
| `setupButton` | Create Vault |
| `setupConfirmPassword` | Confirm password |
| `setupEnterPassword` | Enter password |
| `setupMismatch` | Passwords do not match |
| `setupModerate` | Moderate |
| `setupPasswordStrength` | Password strength: |
| `setupStrong` | Strong |
| `setupTitle` | Set Your Password |
| `setupWeak` | Weak |
| `share` | Share |
| `shareBackup` | Share Backup |
| `shareExtensionImportFailed` | Import Failed |
| `shareExtensionImporting` | Importing to SecretSnap |
| `shareExtensionNoRecognizableFiles` | No recognizable files. Please try again. |
| `shareExtensionOpenPromptMany` | Open SecretSnap to import %lld files. |
| `shareExtensionOpenPromptOne` | Open SecretSnap to import 1 file. |
| `shareExtensionPartialFail` | %lld files could not be recognized; the rest will be handled in SecretSnap. |
| `shareExtensionPleaseWait` | Please wait… |
| `shareExtensionSent` | Sent to SecretSnap |
| `shareExtensionSentCount` | Sent %lld files |
| `shareFileFailed` | Could not prepare files to share. Please try again. |
| `shareImportButton` | Import %lld files |
| `shareImportPending` | %lld files from the share extension are ready to import into your encrypted v… |
| `shareImportTitle` | Import Shared Files |
| `shootInfo` | Capture Details |
| `similarPhotosHint` | similar photos |
| `similarPhotosResult` | similar photos |
| `skip` | Skip |
| `slideshow` | Slideshow |
| `slideshowExit` | Exit Slideshow |
| `someFailures` | Some items could not be processed |
| `sort` | Sort |
| `sortAddedToAlbum` | Added to Album |
| `sortAsc` | Ascending |
| `sortDesc` | Descending |
| `sortFileName` | File Name |
| `sortImportDate` | Import Date |
| `sortLastModified` | Last Modified |
| `sortSize` | File Size |
| `startPage` | Start Page |
| `subscriptionNotConfigured` | Subscriptions are not configured yet. Please try again later. |
| `subscriptionRequired` | This feature requires an active subscription. |
| `tagline` | A private space for your photos and videos. |
| `tagsManageHint` | Manage tags quickly from the More menu. |
| `tagsPlaceholder` | Comma-separated, e.g. travel,family |
| `takePhoto` | Take Photo |
| `themeDark` | Dark |
| `themeLight` | Light |
| `timeoutImmediately` | Immediately |
| `timeoutNever` | Never |
| `totalFileSize` | Total Size |
| `trim` | Trim |
| `tryAgain` | Try Again |
| `unlockButton` | Unlock |
| `unlockEnterPassword` | Enter password |
| `unlockRetrySoon` | Please wait a moment and try again. |
| `unlockTitle` | Unlock Your Private Vault |
| `unlockWrongPassword` | Incorrect password |
| `unpin` | Unpin |
| `unsupportedFileType` | Unsupported file type |
| `unsupportedVersion` | Unsupported encryption version |
| `videoDurationAccessibility` | Video, %lld seconds |
| `videoLoop` | Loop videos |
| `videoMute` | Mute videos by default |
| `videoPlay` | Play |
| `videoPlayback` | Playback |
| `videoReplay` | Replay |
| `videoSpeed` | Speed |
| `videoVolumeHint` | If a video has no sound, check your device or simulator volume. |
| `whatsNewDecoyBody` | Open a separate fake vault with harmless photos when someone asks for your pa… |
| `whatsNewDecoyTitle` | Decoy Password |
| `whatsNewEmergencyLockBody` | Flip your phone face-down to lock the vault instantly |
| `whatsNewEmergencyLockTitle` | Emergency Lock |
| `whatsNewExportFixesBody` | Share and export from the media detail screen now work reliably |
| `whatsNewExportFixesTitle` | Export & Share Fixes |
| `whatsNewNav` | What's New |
| `whatsNewPinchBody` | Pinch and pan photos and videos in the viewer, just like the Photos app |
| `whatsNewPinchTitle` | Pinch to Zoom |
| `whatsNewSubscriptionBody` | Upgrade, restore purchases, and manage your plan from Settings |
| `whatsNewSubscriptionTitle` | Manage Subscription |
| `whatsNewTitle` | SecretSnap v%@ — What's New |
| `wrongBackupPassword` | Incorrect backup password |
| `yes` | Yes |
| `quickActionShareAppTitle` | Share App |
| `quickActionDataLossWarningTitle` | Attention!! |
| `quickActionDataLossWarningSubtitle` | All data is stored locally. Removing the app permanently deletes your vault. |
| `quickActionShareAppMessage` | Check out SecretSnap — a private encrypted vault: %@ |

### Android（0/0 keys）
- 缺 key：0
- 英文残留：0

---

## 补全流程

```bash
# 1. 用 LaoZhang 补全 master.csv
cd IOS && python3 scripts/translate_master_csv.py --all

# 2. 写回 iOS catalog + 导出 CSV
python3 scripts/sync_localization_catalog.py --import-csv --export-csv --report

# 3. 导出 Android values-*
python3 scripts/export_android_strings.py

# 4. Android 独有 key 缺口（values/ 有而 values-* 无）
python3 scripts/translate_android_gaps.py --all
```

