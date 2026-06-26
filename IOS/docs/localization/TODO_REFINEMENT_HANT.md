# zh-Hant 繁体用语精修清单

> 生成时间：2026-06-14 14:13 UTC
> 数据源：`data/translations/master.csv`（`zh-Hans` vs `zh-Hant` 列）
> 检测脚本：`scripts/audit_hant_refinement.py`

## 摘要

| 指标 | 数量 |
|------|------|
| 两列均有值的 key | 565 |
| **简繁完全相同** | **563** |
| 其中含大陆高频术语（疑似机翻） | **348** |
| 简繁相同但无术语命中（品牌/符号等） | 215 |
| 已正确区分简繁 | 2 |

**结论：** 当前 `zh-Hant` 列几乎全部由 `zh-Hans` 原样复制，仅 `accessibilityHidePassword` / `accessibilityShowPassword` 两条已完成字形转换。需按优先级批量替换为台湾惯用繁体用语。

## 优先级说明

| 优先级 | 范围 | 原因 |
|--------|------|------|
| **P0** | 设置、备份、隐私、权限、解锁、保险库 | 安全与设置核心文案，用户信任敏感 |
| **P1** | 确认、导入/导出、删除、恢复、选项、启动 | 主流程操作动词 |
| **P2** | 视频、相册、音频、文件、重复、滤镜 | 媒体与保险库内容描述 |
| **P3** | 应用、设备、网络、订阅、扫描、检测 | 系统与产品功能 |
| **P4** | 关于、帮助、调整、亮度等编辑/杂项 | 次要 UI |

## 高频疑似术语（按命中 key 数排序）

| 术语 | 命中 key 数 | 建议繁体 | 优先级 |
|------|-------------|----------|--------|
| 文件 | 40 | 檔案 | P2 |
| 密码 | 18 | 密碼 | P0 |
| 保存 | 18 | 儲存 | P4 |
| 删除 | 17 | 刪除 | P1 |
| 导入 | 15 | 匯入 | P1 |
| 恢复 | 13 | 還原 | P1 |
| 导出 | 12 | 匯出 | P1 |
| 相册 | 11 | 相簿 | P2 |
| 视频 | 11 | 影片 | P2 |
| 诱饵 | 9 | 誘餌 | P0 |
| 解锁 | 8 | 解鎖 | P0 |
| 选择 | 8 | 選擇 | P1 |
| 重复 | 8 | 重複 | P2 |
| 错误 | 8 | 錯誤 | P3 |
| 设备 | 7 | 裝置 | P3 |
| 订阅 | 7 | 訂閱 | P3 |
| 应用 | 6 | App | P3 |
| 原件 | 6 | 原始檔 | P2 |
| 支持 | 6 | 支援 | P3 |
| 打开 | 6 | 開啟 | P4 |
| 重置 | 6 | 重設 | P1 |
| 保险库 | 5 | 保險庫 | P0 |
| 创建 | 5 | 建立 | P1 |
| 识别 | 5 | 辨識 | P3 |
| 备份 | 4 | 備份 | P0 |
| 锁定 | 4 | 鎖定 | P0 |
| 音频 | 4 | 音訊 | P2 |
| 启用 | 4 | 啟用 | P3 |
| 色调 | 4 | 色調 | P4 |
| 发送 | 4 | 傳送 | P4 |

---

## P0 — 安全与设置（136 条）

| 行号 | key | zh-Hans (= zh-Hant) | 命中术语 |
|------|-----|---------------------|----------|
| 34 | `albumSettings` | 相册设置 | 设置、相册 |
| 40 | `appBackupsSection` | 应用备份 (%lld) | 备份、应用 |
| 58 | `autoLock` | 自动锁定 | 锁定 |
| 59 | `backup` | 备份 | 备份 |
| 60 | `backupFailed` | 备份失败：%@ | 备份 |
| 61 | `backupLocation` | 位置：在我的 iPhone › SecretSnap › 备份 › %@ | 备份 |
| 62 | `backupPasswordMessage` | 您的备份将使用此密码加密。请妥善保管 — 您需要它来恢复。 | 备份、密码、恢复 |
| 63 | `backupPasswordTitle` | 备份密码 | 备份、密码 |
| 64 | `backupSaved` | 备份已保存 | 备份、保存 |
| 65 | `backupSummary` | 为你的保险库创建一份加密备份 | 备份、保险库、创建 |
| 68 | `biometricEnableReason` | 验证您的身份以启用 Face ID / Touch ID 解锁 | 解锁、验证、启用 |
| 69 | `biometricNotAvailable` | 当前设备不支持生物识别解锁 | 解锁、设备、支持、识别 |
| 70 | `biometricSettingFaceID` | Face ID 解锁 | 解锁 |
| 71 | `biometricSettingOpticID` | Optic ID 解锁 | 解锁 |
| 72 | `biometricSettingTouchID` | Touch ID 解锁 | 解锁 |
| 73 | `biometricUnlock` | 使用生物识别解锁 | 解锁、识别 |
| 74 | `biometricUnlockFaceID` | 使用 Face ID 解锁 | 解锁 |
| 75 | `biometricUnlockOpticID` | 使用 Optic ID 解锁 | 解锁 |
| 76 | `biometricUnlockSetting` | 生物识别解锁 | 解锁、识别 |
| 77 | `biometricUnlockTouchID` | 使用 Touch ID 解锁 | 解锁 |
| 78 | `btnDeleteFromVault` | 从保险箱删除 | 保险箱、删除 |
| 80 | `btnKeepInVault` | 保留在保险箱 | 保险箱 |
| 94 | `changePassword` | 修改密码 | 密码 |
| 96 | `chooseBackup` | 选择备份 | 备份、选择 |
| 115 | `currentPassword` | 当前密码 | 密码 |
| 117 | `decoyPassword` | 诱饵密码 | 密码、诱饵 |
| 118 | `decoyPasswordChange` | 更改诱饵密码 | 密码、诱饵 |
| 120 | `decoyPasswordConfirm` | 确认诱饵密码 | 密码、诱饵、确认 |
| 121 | `decoyPasswordCurrent` | 当前诱饵密码 | 密码、诱饵 |
| 122 | `decoyPasswordEnter` | 输入诱饵密码 | 密码、诱饵 |
| 123 | `decoyPasswordMismatch` | 密码不匹配。 | 密码 |
| 124 | `decoyPasswordNew` | 新诱饵密码 | 密码、诱饵 |
| 125 | `decoyPasswordNotConfigured` | 未设置 | 设置 |
| 126 | `decoyPasswordRemove` | 移除诱饵密码 | 密码、诱饵 |
| 127 | `decoyPasswordRemoveConfirm` | 这将删除假保险库及其中存储的所有照片。您的真实保险库不受影响。 | 保险库、删除、存储 |
| 128 | `decoyPasswordSameAsPrimary` | 诱饵密码必须与您的真实密码不同。 | 密码、诱饵 |
| 129 | `decoyPasswordSet` | 设置诱饵密码 | 设置、密码、诱饵 |
| 130 | `decoyPasswordSetSuccess` | 诱饵密码已保存。请添加无害照片到假保险库，使其看起来自然。 | 密码、诱饵、保险库、保存、添加 |
| 132 | `decoyPasswordSummary` | 当有人询问您的密码时，打开一个包含无害照片的单独假保管库。 | 密码、打开 |
| 136 | `deleteBackup` | 删除备份 | 备份、删除 |
| 145 | `deleteExportedSummary` | 导出到系统相册后自动从保险库中删除原件 | 保险库、删除、导出、相册、原件 |
| 147 | `deleteFromVault` | 从保险库删除 | 保险库、删除 |
| 148 | `deleteFromVaultMessage` | 从保险库永久删除 %lld 个文件。 | 保险库、删除、文件 |
| 149 | `deleteFromVaultTitle` | 从保险库删除 | 保险库、删除 |
| 175 | `emergencyLock` | 紧急锁定 | 锁定 |
| 176 | `emergencyLockDescription` | 把设备翻面放下，应用会立即锁定，防止他人查看您的私密照片。 | 锁定、查看、应用、设备 |
| 177 | `emergencyLockEnable` | 启用紧急锁定 | 锁定、启用 |
| 178 | `emergencyLockFlipTitle` | 翻面锁定 | 锁定 |
| 179 | `emergencyLockFooter` | 将手机屏幕朝下、平放在桌面时触发锁定。需要设备支持运动传感器。 | 锁定、设备、屏幕、支持 |
| 180 | `emergencyLockUnavailable` | 此设备不支持运动传感器，无法使用紧急锁定。 | 锁定、设备、支持 |
| 188 | `exportCompleteMessage` | 已保存至相册。要从鲁班保险箱中删除这 %lld 个原件吗？ 删除后将只保留相册中的副本，保险箱内的原件将无法恢复。 | 保险箱、恢复、删除、相册、原件、保存 |
| 191 | `exportNoPermission` | 没有权限保存到照片。请在设置中允许完全访问 › SecretSnap › 照片。 | 设置、权限、保存 |
| 242 | `importCameraSubtitle` | 使用相机拍摄并直接保存到您的隐私库 | 隐私、保存 |
| 256 | `importRestoreDescription` | 从 SecretSnap 备份恢复，文件会合并到现有相册中。 | 备份、恢复、相册、文件 |
| 257 | `importRestoreTitle` | 恢复备份 | 备份、恢复 |
| 260 | `importVoiceSubtitle` | 录制语音备忘录并保存到您的隐私库 | 隐私、录制、保存 |
| 263 | `intrusionAlertAttempt` | 密码错误尝试 | 密码、错误 |
| 264 | `intrusionAlertAttemptNoPhoto` | 密码错误（未拍到照片） | 密码、错误 |
| 265 | `intrusionAlertCameraRequiredMessage` | 请在「设置 › SecretSnap › 相机」中允许访问，以启用入侵警报。 | 设置、启用 |
| 266 | `intrusionAlertCameraRequiredTitle` | 需要相机权限 | 权限 |
| 269 | `intrusionAlertDescription` | 每当有人输入错误的密码时，我们会记录时间和日期，并使用前置摄像头拍摄一张照片。 | 密码、错误 |
| 271 | `intrusionAlertEmptyMessage` | 启用后，错误的解锁密码尝试会显示在这里。 | 解锁、密码、启用、错误、显示 |
| 274 | `intrusionAlertFooter` | 需要相机权限。照片仅保存在本机，不会上传。开启后可在下方测试拍摄是否正常。 | 权限、上传、保存 |
| 276 | `intrusionAlertNoFrontCamera` | 此设备没有前置摄像头，只能记录错误密码尝试，无法拍摄照片。 | 密码、设备、错误 |
| 278 | `intrusionAlertPhotoUnavailableHint` | 已记录此次错误密码尝试，但相机未能完成拍摄。请确认已授予相机权限。 | 权限、密码、确认、错误 |
| 280 | `intrusionAlertTestFailed` | 测试失败：已记录尝试但未拍到照片，请检查相机权限或重启 App 后重试。 | 权限 |
| 284 | `invalidBackup` | 无效的备份文件 | 备份、文件 |
| 286 | `invalidPassword` | 密码错误 | 密码、错误 |
| 287 | `keepInVault` | 保留在保险库 | 保险库 |
| 289 | `keyDerivationFailed` | 密钥派生失败 | 密钥 |
| 294 | `lockStorefrontSubtitle` | 开始 7 天免费试用，解锁军事级本地加密、自动入侵警报与安全本地备份。 | 备份、解锁、免费、试用 |
| 295 | `lockStorefrontTitle` | 你的私密保险库已锁定 | 锁定、保险库 |
| 310 | `noAppBackups` | 尚无备份。请先从备份页面创建一个。 | 备份、创建 |
| 312 | `noPasswordProtection` | 未设置密码保护 | 设置、密码 |
| 320 | `onboardingSlide1Bullet1` | · 你的私密相册保险箱 | 保险箱、相册 |
| 325 | `onboardingSlide2Bullet1` | · 密码仅在设备本地使用 | 密码、设备 |
| 326 | `onboardingSlide2Bullet2` | · 文件加密后存入保险库 | 保险库、文件 |
| 327 | `onboardingSlide2Bullet3` | · 不上传云端，隐私由你掌握 | 隐私、上传 |
| 329 | `onboardingSlide3Bullet1` | · 支持 Face ID / 指纹快速解锁 | 解锁、指纹、支持 |
| 331 | `onboardingSlide3Bullet3` | · 入侵警报：记录错误密码尝试 | 密码、错误 |
| 332 | `onboardingSlide3Bullet4` | 使用面容 ID / 指纹 ID 快速解锁 | 解锁、指纹 |
| 333 | `onboardingSlide3Subtitle` | 当有人询问您的密码时保持冷静 | 密码 |
| 334 | `onboardingSlide3Title` | 快速解锁 | 解锁 |
| 336 | `originalsNotDeleted` | 原件未被删除（已取消或权限被拒绝） | 权限、删除、原件 |
| 338 | `password` | 密码 | 密码 |
| 358 | `paywallPrivacy` | 隐私政策 | 隐私 |
| 363 | `paywallTitle` | 解锁你的私密保险库 | 解锁、保险库 |
| 372 | `photoPickerOpenSettings` | 打开设置 | 设置、打开 |
| 374 | `photoPickerPermissionTitle` | 需要相册访问权限 | 权限、相册 |
| 403 | `recoveryForgotPassword` | 忘记密码 | 密码 |
| 405 | `recoveryNotConfigured` | 密码恢复未配置。 | 密码、恢复、配置 |
| 406 | `recoveryNotConfiguredMessage` | 在设置中设置安全问题，前提是您已登录。没有它，忘记密码将导致数据永久丢失。 | 设置、密码、登录 |
| 407 | `recoveryNotConfiguredTitle` | 未设置恢复 | 设置、恢复 |
| 416 | `recoveryRemoveConfirm` | 您将无法再通过安全问题重置密码。您的保险库数据不会被删除。 | 密码、保险库、删除、重置 |
| 417 | `recoveryRescueEmailConfigured` | 此设备上已保存恢复电子邮件提示（出于隐私原因不显示）。 | 隐私、恢复、设备、保存、显示 |
| 421 | `recoveryResetPassword` | 重置密码 | 密码、重置 |
| 422 | `recoverySave` | 保存恢复设置 | 设置、恢复、保存 |
| 423 | `recoverySaveSuccess` | 密码恢复设置已保存。 | 设置、密码、恢复、保存 |
| 424 | `recoverySecurityWarning` | SecretSnap 仅使用本地加密。恢复数据保留在此设备上。如果您忘记了密码和安全答案，您的数据将无法恢复——即使是我们也无法恢复。 | 密码、恢复、设备 |
| 425 | `recoverySetNewPassword` | 设置新密码 | 设置、密码 |
| 427 | `recoveryTitle` | 密码恢复 | 密码、恢复 |
| 428 | `recoveryUpdate` | 更新恢复设置 | 设置、恢复 |
| 435 | `resetConfirm` | 此操作不可撤销。将删除保险库内所有照片、相簿、密码与设置，如同首次安装。 | 设置、密码、保险库、删除、安装 |
| 436 | `resetVault` | 重置保险库 | 保险库、重置 |
| 438 | `resetVaultFooter` | 您需要重新设置密码，如同首次安装。请先备份重要数据。 | 设置、备份、密码、安装 |
| 440 | `resetVaultItemBackups` | 应用内备份列表（设备上的 .zip 文件需手动删除） | 备份、删除、文件、应用、设备 |
| 442 | `resetVaultItemPreferences` | 所有偏好设置（将恢复为默认值） | 设置、恢复、默认 |
| 443 | `resetVaultItemSecurity` | 密码与 Face ID 解锁设置 | 设置、解锁、密码 |
| 444 | `resetVaultPasswordHint` | 输入您当前的密码以进行验证。所有数据将在验证后立即被擦除。 | 密码、验证 |
| 445 | `resetVaultSummary` | 永久清空全部数据，需重新设置密码 | 设置、密码 |
| 446 | `resetVaultTitle` | 重置保险库 | 保险库、重置 |
| 448 | `resetVaultWillDelete` | 重置将永久擦除您保险库中的所有内容： | 保险库、重置 |
| 450 | `restoreBackup` | 恢复备份 | 备份、恢复 |
| 452 | `restorePasswordMessage` | 输入创建备份时使用的密码。恢复将合并到您当前的保险库中，而不会删除现有文件。 | 备份、密码、保险库、恢复、删除、创建 +1 |
| 453 | `restorePasswordTitle` | 恢复密码 | 密码、恢复 |
| 454 | `restoreProgressTitle` | 正在恢复备份 | 备份、恢复 |
| 475 | `sessionRequired` | 请先解锁保险库 | 解锁、保险库 |
| 477 | `settings` | 设置 | 设置 |
| 484 | `settingsSubscriptionSummary` | 解锁导入、备份、诱饵密码、入侵警报和所有高级安全功能。 | 备份、解锁、密码、诱饵、导入 |
| 487 | `setupConfirmPassword` | 再次输入密码 | 密码 |
| 488 | `setupEnterPassword` | 请输入密码 | 密码 |
| 489 | `setupMismatch` | ⚠️ 两次输入的密码不一致 | 密码 |
| 491 | `setupPasswordStrength` | 密码强度： | 密码 |
| 493 | `setupTitle` | 设置你的密码 | 设置、密码 |
| 496 | `shareBackup` | 分享备份 | 备份 |
| 508 | `shareImportPending` | %lld 个来自共享扩展的文件准备好导入到您的加密保险库中。 | 保险库、导入、文件 |
| 546 | `unlockButton` | 解锁 | 解锁 |
| 547 | `unlockEnterPassword` | 请输入密码 | 密码 |
| 549 | `unlockTitle` | 解锁你的私密相册 | 解锁、相册 |
| 550 | `unlockWrongPassword` | ⚠️ 密码错误 | 密码、错误 |
| 570 | `whatsNewDecoyBody` | 当他人索要密码时，可打开一个装有无害照片的虚假保险库。需要 Pro。 | 密码、保险库、打开 |
| 571 | `whatsNewDecoyTitle` | 诱饵密码 | 密码、诱饵 |
| 572 | `whatsNewEmergencyLockBody` | 将手机面朝下翻转即可立即锁定保险库 | 锁定、保险库 |
| 573 | `whatsNewEmergencyLockTitle` | 紧急锁定 | 锁定 |
| 579 | `whatsNewSubscriptionBody` | 在设置中升级、恢复购买并管理您的方案 | 设置、恢复、购买、升级 |
| 582 | `wrongBackupPassword` | 备份密码不正确 | 备份、密码 |

---

## P1 — 核心流程（105 条）

| 行号 | key | zh-Hans (= zh-Hant) | 命中术语 |
|------|-----|---------------------|----------|
| 36 | `albumsPlaceholder` | 创建你的第一个相簿 | 创建 |
| 46 | `assetTaskExportSubtitle` | 正在安全解密并准备导出… | 导出 |
| 47 | `assetTaskExportTitle` | 安全导出 | 导出 |
| 49 | `assetTaskImportSubtitle` | 正在加密并安全导入… | 导入 |
| 50 | `assetTaskImportTitle` | 安全导入 | 导入 |
| 53 | `assetTaskMinimizedExport` | 导出中… | 导出 |
| 54 | `assetTaskMinimizedImport` | 导入中… | 导入 |
| 79 | `btnDeleteOriginals` | 删除原件 | 删除、原件 |
| 95 | `chooseAudioExport` | 选择导出音频文件的位置 | 导出、选择、音频、文件 |
| 98 | `chooseExportTitle` | 选择导出方式 | 导出、选择 |
| 102 | `confirm` | 确认 | 确认 |
| 103 | `continue` | 继续 | 继续 |
| 106 | `coverPhotoPicker` | 选择封面 | 选择 |
| 107 | `create` | 创建 | 创建 |
| 133 | `delete` | 删除 | 删除 |
| 134 | `deleteAlbum` | 删除相册 | 删除、相册 |
| 135 | `deleteAlbumConfirmMessage` | 删除相册「%@」？  其中的照片和视频仍保留在「全部文件」中。 | 删除、视频、相册、文件 |
| 137 | `deleteBackupConfirm` | 永久删除此设备上的“%@”。\n%@ | 删除、设备 |
| 138 | `deleteComplete` | 删除完成 | 删除 |
| 139 | `deleteConfirm` | 删除 | 删除 |
| 140 | `deleteDuplicates` | 删除重复项 | 删除、重复 |
| 141 | `deleteDuplicatesConfirmMessage` | 永久删除 %lld 张重复照片。 | 删除、重复 |
| 142 | `deleteExact` | 删除重复项 | 删除、重复 |
| 143 | `deleteExactDuplicates` | 删除完全重复项 | 删除、重复 |
| 144 | `deleteExported` | 导出后删除原件 | 删除、导出、原件 |
| 146 | `deleteFileConfirm` | 删除此文件吗？此操作无法撤销。 | 删除、文件 |
| 150 | `deleteImported` | 导入后删除原文件 | 删除、导入、文件 |
| 151 | `deleteImportedSummary` | 导入完成后自动删除系统相册中的原文件 | 删除、导入、相册、文件 |
| 152 | `deleteItemsCount` | 删除 %lld 项 | 删除 |
| 153 | `deleteMediaConfirm` | 删除此 %@ 吗？此操作无法撤销。 | 删除 |
| 154 | `deleteOriginalNote` | 删除原文件需要系统确认 | 确认、删除、文件 |
| 155 | `deleteOriginals` | 删除原文件 | 删除、文件 |
| 156 | `deleteRecord` | 删除记录 | 删除 |
| 157 | `deleteRecordConfirm` | 永久删除此入侵记录及其照片。 | 删除 |
| 158 | `deleteSimilar` | 删除相似项 | 删除 |
| 159 | `deleteSimilarDuplicates` | 删除相似照片 | 删除 |
| 160 | `deletedFromPhotosCount` | %lld 项已从照片中删除 | 删除 |
| 161 | `deletedFromVaultCount` | %lld 项已从SecretSnap中删除 | 删除 |
| 162 | `deleting` | 正在删除… | 删除 |
| 166 | `duplicatesDeleted` | 已删除 %lld 张%@ | 删除 |
| 167 | `edit` | 编辑 | 编辑 |
| 170 | `editSaveFailed` | 无法保存编辑内容，请重试。 | 编辑、保存 |
| 171 | `editSaveTitle` | 保存编辑 | 编辑、保存 |
| 172 | `editSavedCopySuffix` | 已编辑 | 编辑 |
| 174 | `editUnsupported` | 此文件类型无法编辑 | 编辑、文件 |
| 187 | `export` | 导出 | 导出 |
| 189 | `exportCompleteTitle` | 导出完成 | 导出 |
| 190 | `exportFailedRetry` | 导出失败，请重试 | 导出 |
| 193 | `exportResult` | 导出结果 | 导出 |
| 194 | `exportResultTitle` | 导出结果 | 导出 |
| 200 | `exporting` | 正在导出… | 导出 |
| 230 | `footprintEmptyMessage` | 导入带有位置信息的照片后，即可在地图上查看足迹。 | 导入、查看、信息 |
| 239 | `importActionWithCount` | 导入（%lld） | 导入 |
| 241 | `importAudioTitle` | 从文件导入音频 | 导入、音频、文件 |
| 244 | `importCancelledCount` | 已取消 — 导入 %lld 项 | 导入 |
| 245 | `importCompleteMessage` | 要从系统相册中删除这 %lld 个原件吗？ 系统会要求您确认删除。此操作无法撤销。 | 确认、删除、相册、原件 |
| 246 | `importCompleteTitle` | 导入完成 | 导入 |
| 247 | `importDate` | 导入时间 | 导入 |
| 248 | `importDeleteWarning` | 导入后将删除原文件 | 删除、导入、文件 |
| 249 | `importFailedRetry` | 导入失败。请再试一次。 | 导入 |
| 250 | `importFromFiles` | 从文件导入 | 导入、文件 |
| 251 | `importGeneralSubtitle` | 从文件应用导入图片、视频或音频 | 导入、视频、音频、图片、文件、应用 |
| 252 | `importLabel` | 导入 | 导入 |
| 253 | `importNewFilesDescription` | 从系统相册中导入照片和视频。 | 导入、视频、相册 |
| 254 | `importNewFilesTitle` | 导入新文件 | 导入、文件 |
| 258 | `importSuccessCount` | 成功导入 %lld 项 | 导入 |
| 259 | `importSuccessOne` | 成功导入 1 项 | 导入 |
| 261 | `importing` | 正在导入文件 | 导入、文件 |
| 319 | `onboardingSkip` | 跳过 | 跳过 |
| 321 | `onboardingSlide1Bullet2` | · 照片与视频本地加密存储 | 存储、视频 |
| 337 | `originalsNotFoundInPhotos` | 无法在照片中找到原件。请在照片应用中手动删除它们。 | 删除、原件、应用 |
| 359 | `paywallRestore` | 恢复购买 | 恢复、购买 |
| 373 | `photoPickerPermissionMessage` | SecretSnap需要访问您的相册才能导入照片和视频。 | 导入、视频、相册 |
| 380 | `photosExported` | 照片已导出 | 导出 |
| 381 | `pickZipFromFiles` | 从文件中选择.zip | 选择、文件 |
| 401 | `recoveryConfirmAnswer` | 确认答案 | 确认 |
| 414 | `recoveryQuestionRequired` | 请选择或输入一个安全问题。 | 选择 |
| 415 | `recoveryRemove` | 移除恢复 | 恢复 |
| 418 | `recoveryRescueEmailHint` | 仅以哈希形式本地存储。SecretSnap 从不发送电子邮件——这是您设备上的个人提醒。 | 存储、设备、发送 |
| 419 | `recoveryRescueEmailOptional` | 恢复电子邮件（可选） | 恢复 |
| 437 | `resetVaultClear` | 擦除并重置 | 重置 |
| 447 | `resetVaultUnderstand` | 我明白，继续 | 继续 |
| 451 | `restoreFailed` | 恢复失败：%@ | 恢复 |
| 455 | `restoreSuccess` | 恢复成功完成 | 恢复 |
| 456 | `revert` | 恢复 | 恢复 |
| 466 | `select` | 选择 | 选择 |
| 467 | `selectAlbumTitle` | 选择相簿 | 选择 |
| 470 | `selectImportDestinationHint` | 导入前请选择要放入的相簿，以便管理文件并删除系统相册原文件。 | 删除、导入、选择、相册、文件 |
| 471 | `selectImportDestinationTitle` | 选择导入位置 | 导入、选择 |
| 472 | `selectItems` | 选择项目 | 选择 |
| 480 | `settingsRestoreSuccess` | 您的订阅已恢复。 | 恢复、订阅 |
| 486 | `setupButton` | 创建 | 创建 |
| 497 | `shareExtensionImportFailed` | 导入失败 | 导入 |
| 498 | `shareExtensionImporting` | 正在导入到 SecretSnap | 导入 |
| 500 | `shareExtensionOpenPromptMany` | 打开 SecretSnap 以导入 %lld 个文件。 | 导入、文件、打开 |
| 501 | `shareExtensionOpenPromptOne` | 打开 SecretSnap 以导入 1 个文件。 | 导入、文件、打开 |
| 507 | `shareImportButton` | 导入 %lld 个文件 | 导入、文件 |
| 509 | `shareImportTitle` | 导入共享文件 | 导入、文件 |
| 513 | `skip` | 跳过 | 跳过 |
| 522 | `sortImportDate` | 导入时间 | 导入 |
| 525 | `startPage` | 启动页 | 启动 |
| 558 | `videoMute` | 默认静音视频 | 默认、视频 |
| 574 | `whatsNewExportFixesBody` | 媒体详情页的分享与导出现在更稳定 | 导出 |
| 575 | `whatsNewExportFixesTitle` | 导出与分享修复 | 导出 |
| 577 | `whatsNewPinchBody` | 在查看器中双指缩放并拖动照片和视频，与「照片」应用一样 | 查看、视频、应用 |

---

## P2 — 媒体与保险库（53 条）

| 行号 | key | zh-Hans (= zh-Hant) | 命中术语 |
|------|-----|---------------------|----------|
| 16 | `aboutTagline` | 为你的照片和视频打造的私密空间。 | 视频 |
| 33 | `albumName` | 相册名称 | 相册 |
| 37 | `allFiles` | 全部文件 | 文件 |
| 57 | `audioBadge` | 音频 | 音频 |
| 81 | `btnKeepOriginals` | 保留原件 | 原件 |
| 97 | `chooseExportMessage` | 照片和视频保存到照片；音频可以分享给其他应用（文件、AirDrop等）。 | 视频、音频、文件、应用、保存 |
| 168 | `editOverwriteOriginal` | 覆盖原文件 | 文件 |
| 169 | `editSaveAsNew` | 另存为新文件 | 文件 |
| 184 | `exactDuplicatesHint` | 完全重复的照片 | 重复 |
| 185 | `exactDuplicatesResult` | 重复照片 | 重复 |
| 186 | `exactOnly` | 仅完全重复 | 重复 |
| 197 | `exportShareTitle` | 分享 / 保存到文件 | 文件、保存 |
| 198 | `exportToPhotosSubtitle` | 照片和视频将保存到照片；音频仍然使用分享 | 视频、音频、保存 |
| 203 | `fileCount` | 文件数量 | 文件 |
| 204 | `fileName` | 文件名 | 文件 |
| 205 | `fileNameSection` | 文件名称 | 文件 |
| 206 | `fileSize` | 文件大小 | 文件 |
| 207 | `fileType` | 文件类型 | 文件 |
| 208 | `files` | 个文件吗？ | 文件 |
| 209 | `filesShortcut` | 文件 | 文件 |
| 212 | `filterAudio` | 音频 | 音频 |
| 219 | `filterPhotos` | 图片 | 图片 |
| 222 | `filterVideos` | 视频 | 视频 |
| 237 | `galleryPlaceholder` | 相册里还没有任何文件 | 相册、文件 |
| 285 | `invalidHeader` | 无效的文件头 | 文件 |
| 288 | `keepOriginals` | 保留原文件 | 文件 |
| 300 | `mediaKindAudio` | 音频 | 音频 |
| 302 | `mediaKindVideo` | 视频 | 视频 |
| 305 | `moveAlbum` | 移动相册 | 相册 |
| 322 | `onboardingSlide1Bullet3` | · 与系统相册完全隔离 | 相册 |
| 335 | `openInFiles` | 在文件中打开 | 文件、打开 |
| 368 | `photoPickerEmptyMessage` | 此图库视图中未找到照片或视频。 | 视频 |
| 369 | `photoPickerEmptyTitle` | 无媒体文件 | 文件 |
| 370 | `photoPickerLoadFailedMessage` | 无法加载相册，请重试。 | 相册、加载 |
| 391 | `recordingDone` | 录制完成 — 点击保存 | 录制、保存 |
| 432 | `removedFromAlbumCount` | %lld 项已从相册中移除 | 相册 |
| 439 | `resetVaultItemAlbums` | 所有相册、标签和备注 | 相册、备注 |
| 441 | `resetVaultItemMedia` | 所有照片、视频和音频 | 视频、音频 |
| 462 | `scanningExact` | 正在搜索重复照片 | 重复、搜索 |
| 469 | `selectAllDuplicates` | 全选重复项 | 重复 |
| 499 | `shareExtensionNoRecognizableFiles` | 没有可识别的文件。请重试。 | 文件、识别 |
| 502 | `shareExtensionPartialFail` | %lld 个文件无法识别；其余文件将在 SecretSnap 中处理。 | 文件、识别 |
| 505 | `shareExtensionSentCount` | 已发送 %lld 个文件 | 文件、发送 |
| 506 | `shareFileFailed` | 无法准备共享文件。请再试一次。 | 文件 |
| 521 | `sortFileName` | 文件名 | 文件 |
| 524 | `sortSize` | 文件大小 | 文件 |
| 528 | `tagline` | 为你的照片和视频打造的私密空间。 | 视频 |
| 552 | `unsupportedFileType` | 不支持的文件类型 | 文件、支持 |
| 555 | `videoBadge` | 视频 | 视频 |
| 556 | `videoDurationAccessibility` | 视频,%lld 秒 | 视频 |
| 557 | `videoLoop` | 循环播放视频 | 视频 |
| 563 | `videoSection` | 视频 | 视频 |
| 569 | `videoVolumeHint` | 如果视频没有声音，请检查您的设备或模拟器音量。 | 视频、设备 |

---

## P3 — 系统与产品（29 条）

| 行号 | key | zh-Hans (= zh-Hant) | 命中术语 |
|------|-----|---------------------|----------|
| 39 | `allowScreenshotsSummary` | 允许在近期任务中截屏。修改后需重启应用。 | 应用 |
| 66 | `basicInfo` | 基本信息 | 信息 |
| 84 | `cameraUnavailable` | 当前设备没有可用相机（例如模拟器），无法使用拍照功能。 | 设备 |
| 91 | `categoryApp` | 应用 | 应用 |
| 119 | `decoyPasswordConfigured` | 已配置 | 配置 |
| 164 | `details` | 详细信息 | 信息 |
| 196 | `exportShareSubtitle` | 通过系统分享面板发送到其他应用 | 应用、发送 |
| 233 | `footprintLoading` | 正在加载足迹… | 加载 |
| 240 | `importAudioSubtitle` | 支持 MP3、WAV、FLAC 等格式 | 支持 |
| 268 | `intrusionAlertClearAllConfirm` | 确定要清空所有入侵日志和照片吗？此操作无法撤销。 | 日志 |
| 273 | `intrusionAlertEnable` | 启用入侵警报 | 启用 |
| 291 | `loading` | 加载中… | 加载 |
| 293 | `lockStorefrontCTA` | 开始 7 天免费试用 | 免费、试用 |
| 323 | `onboardingSlide1Subtitle` | 零云端、零网络泄露 | 网络 |
| 342 | `paywallLegalNotice` | 费用将从你的 Apple ID 账户扣除。订阅将自动续费，除非在当前周期结束前至少 24 小时取消。 | 订阅、账户 |
| 364 | `paywallTry7DaysFree` | 免费试用 7 天 | 免费、试用 |
| 371 | `photoPickerLoadFailedTitle` | 加载失败 | 加载 |
| 461 | `scanComplete` | 扫描完成 | 扫描 |
| 463 | `scanningSimilar` | 正在搜索相似照片 | 搜索 |
| 464 | `search` | 搜索 | 搜索 |
| 465 | `searching` | 搜索中… | 搜索 |
| 478 | `settingsManageSubscription` | 管理订阅 | 订阅 |
| 479 | `settingsRestoreNotFound` | 未找到此 Apple ID 的有效订阅。 | 订阅 |
| 483 | `settingsSubscriptionInactive` | 未订阅 | 订阅 |
| 485 | `settingsUpgradePlan` | 升级到专业版 | 升级 |
| 526 | `subscriptionNotConfigured` | 订阅服务尚未配置，请稍后再试。 | 配置、订阅 |
| 527 | `subscriptionRequired` | 此功能需要订阅会员。 | 订阅 |
| 553 | `unsupportedVersion` | 不支持的加密版本 | 支持 |
| 580 | `whatsNewSubscriptionTitle` | 管理订阅 | 订阅 |

---

## P4 — 编辑与杂项（25 条）

| 行号 | key | zh-Hans (= zh-Hant) | 命中术语 |
|------|-----|---------------------|----------|
| 13 | `abort` | 中止 | 中止 |
| 14 | `aborted` | 已中止 | 中止 |
| 15 | `about` | 关于SecretSnap | 关于 |
| 19 | `addNote` | 添加备注 | 添加、备注 |
| 20 | `addToAlbum` | 添加到相簿 | 添加 |
| 21 | `adjust` | 调整 | 调整 |
| 23 | `adjustBrightness` | 亮度 | 亮度 |
| 24 | `adjustBrilliance` | 光泽 | 光泽 |
| 25 | `adjustContrast` | 对比度 | 对比度 |
| 27 | `adjustHighlights` | 高光 | 高光 |
| 28 | `adjustSaturation` | 饱和度 | 饱和度 |
| 29 | `adjustShadows` | 阴影 | 阴影 |
| 30 | `adjustTint` | 色调 | 色调 |
| 100 | `close` | 关闭 | 关闭 |
| 112 | `cropHint` | 捏合以缩放，拖动以调整构图 | 调整 |
| 173 | `editSaving` | 保存中… | 保存 |
| 195 | `exportSavedToPhotos` | 成功保存到照片 | 保存 |
| 199 | `exportToPhotosTitle` | 保存到照片 | 保存 |
| 214 | `filterDramaticCool` | 戏剧性冷色调 | 色调 |
| 215 | `filterDramaticWarm` | 戏剧性暖色调 | 色调 |
| 221 | `filterSilvertone` | 银色调 | 色调 |
| 313 | `noteSection` | 备注 | 备注 |
| 314 | `off` | 关闭 | 关闭 |
| 460 | `save` | 保存 | 保存 |
| 504 | `shareExtensionSent` | 已发送到 SecretSnap | 发送 |

---

## 已正确区分简繁（参考样例）

| 行号 | key | zh-Hans | zh-Hant |
|------|-----|---------|---------|
| 17 | `accessibilityHidePassword` | 隐藏密码 | 隱藏密碼 |
| 18 | `accessibilityShowPassword` | 显示密码 | 顯示密碼 |

---

## 批量修正

1. 使用 `data/translations/hans_to_hant_terms.json`（或 `.csv`）
2. **先替换长短语、再替换单字**（避免「导入」被拆成「匯入」→「匯入」错乱）
3. 跑完后执行：

```bash
cd IOS
python3 scripts/sync_localization_catalog.py --import-csv --export-csv
python3 scripts/export_android_strings.py
python3 scripts/audit_hant_refinement.py --write-report
```

> 注意：「应用」→ `App` 需按上下文人工复核；「恢复」在备份场景用「還原」。

