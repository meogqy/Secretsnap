import Foundation

enum L10n {

    private static func t(_ key: String.LocalizationValue) -> String {
        LocalizationDebugMode.resolve(key, bundle: LocalizationManager.appBundle)
    }

    // Common
    static var loading: String { t("loading") }
    static var password: String { t("password") }
    static var delete: String { t("delete") }
    static var export: String { t("export") }
    static var error: String { t("error") }
    static var yes: String { t("yes") }
    static var no: String { t("no") }
    static var on: String { t("on") }
    static var off: String { t("off") }
    static var ok: String { t("ok") }
    static var areYouSure: String { t("areYouSure") }
    static var cancel: String { t("cancel") }
    static var create: String { t("create") }
    static var rename: String { t("rename") }
    static var save: String { t("save") }
    static var tryAgain: String { t("tryAgain") }
    static var `continue`: String { t("continue") }
    static var close: String { t("close") }
    static var abort: String { t("abort") }
    static var finished: String { t("finished") }

    // App
    static var appName: String { t("appName") }
    static var tagline: String { t("tagline") }

    // Home screen quick actions
    static var quickActionShareAppTitle: String { t("quickActionShareAppTitle") }
    static var quickActionDataLossWarningTitle: String { t("quickActionDataLossWarningTitle") }
    static var quickActionDataLossWarningSubtitle: String { t("quickActionDataLossWarningSubtitle") }
    static func quickActionShareAppMessage(_ url: String) -> String {
        String(format: t("quickActionShareAppMessage"), url)
    }

    // Onboarding
    static var onboardingNext: String { t("onboardingNext") }
    static var onboardingFinish: String { t("onboardingFinish") }
    static var onboardingSkip: String { t("onboardingSkip") }
    static var onboardingSlide1Title: String { t("onboardingSlide1Title") }
    static var onboardingSlide1Subtitle: String { t("onboardingSlide1Subtitle") }
    static var onboardingSlide1Bullet1: String { t("onboardingSlide1Bullet1") }
    static var onboardingSlide1Bullet2: String { t("onboardingSlide1Bullet2") }
    static var onboardingSlide1Bullet3: String { t("onboardingSlide1Bullet3") }
    static var onboardingSlide2Title: String { t("onboardingSlide2Title") }
    static var onboardingSlide2Bullet1: String { t("onboardingSlide2Bullet1") }
    static var onboardingSlide2Bullet2: String { t("onboardingSlide2Bullet2") }
    static var onboardingSlide2Bullet3: String { t("onboardingSlide2Bullet3") }
    static var onboardingSlide3Title: String { t("onboardingSlide3Title") }
    static var onboardingSlide3Subtitle: String { t("onboardingSlide3Subtitle") }
    static var onboardingSlide3Bullet1: String { t("onboardingSlide3Bullet1") }
    static var onboardingSlide3Bullet2: String { t("onboardingSlide3Bullet2") }
    static var onboardingSlide3Bullet3: String { t("onboardingSlide3Bullet3") }
    static var onboardingSlide3Bullet4: String { t("onboardingSlide3Bullet4") }
    static var onboardingSlide4Title: String { t("onboardingSlide4Title") }
    static var onboardingSlide4Bullet1: String { t("onboardingSlide4Bullet1") }
    static var onboardingSlide4Bullet2: String { t("onboardingSlide4Bullet2") }
    static var onboardingSlide4Bullet3: String { t("onboardingSlide4Bullet3") }
    static var onboardingSlide5Title: String { t("onboardingSlide5Title") }
    static var onboardingSlide5Bullet1: String { t("onboardingSlide5Bullet1") }
    static var onboardingSlide5Bullet2: String { t("onboardingSlide5Bullet2") }
    static var onboardingSlide5Bullet3: String { t("onboardingSlide5Bullet3") }

    // Subscription / Paywall
    static var subscriptionNotConfigured: String { t("subscriptionNotConfigured") }
    static var paywallTitle: String { t("paywallTitle") }
    static var paywallSubtitle: String { t("paywallSubtitle") }
    static var paywallTry7DaysFree: String { t("paywallTry7DaysFree") }
    static var paywallMostPopular: String { t("paywallMostPopular") }
    static var paywallSave65: String { t("paywallSave65") }
    static var paywallAnnual: String { t("paywallAnnual") }
    static var paywallWeekly: String { t("paywallWeekly") }
    static var paywallMonthly: String { t("paywallMonthly") }
    static var paywallLifetime: String { t("paywallLifetime") }
    static var paywallPerYear: String { t("paywallPerYear") }
    static var paywallPerWeekImmediate: String { t("paywallPerWeekImmediate") }
    static var paywallPerMonthImmediate: String { t("paywallPerMonthImmediate") }
    static func paywallPricePerWeek(_ price: String) -> String {
        String(format: t("paywallPricePerWeek"), price)
    }
    static func paywallPricePerMonth(_ price: String) -> String {
        String(format: t("paywallPricePerMonth"), price)
    }
    static func paywallPricePerYear(_ price: String) -> String {
        String(format: t("paywallPricePerYear"), price)
    }
    static func paywallPriceLifetime(_ price: String) -> String {
        String(format: t("paywallPriceLifetime"), price)
    }
    static var paywallBilledImmediately: String { t("paywallBilledImmediately") }
    static var paywallPeriodWeek: String { t("paywallPeriodWeek") }
    static var paywallPeriodMonth: String { t("paywallPeriodMonth") }
    static var paywallPeriodYear: String { t("paywallPeriodYear") }
    static func paywallPeriodDay(_ count: Int) -> String {
        String(format: t("paywallPeriodDay"), count)
    }
    static var paywallOneTime: String { t("paywallOneTime") }
    static var paywallBenefitBackup: String { t("paywallBenefitBackup") }
    static var paywallBenefitDecoy: String { t("paywallBenefitDecoy") }
    static var paywallBenefitIntrusion: String { t("paywallBenefitIntrusion") }
    static var paywallBenefitEmergency: String { t("paywallBenefitEmergency") }
    static var paywallLegalNotice: String { t("paywallLegalNotice") }
    static var paywallTerms: String { t("paywallTerms") }
    static var paywallPrivacy: String { t("paywallPrivacy") }
    static var paywallRestore: String { t("paywallRestore") }
    static var settingsSubscription: String { t("settingsSubscription") }
    static var settingsSubscriptionActive: String { t("settingsSubscriptionActive") }
    static var settingsSubscriptionStatusLifetime: String { t("settingsSubscriptionStatusLifetime") }
    static var settingsSubscriptionStatusAnnual: String { t("settingsSubscriptionStatusAnnual") }
    static var settingsSubscriptionStatusMonthly: String { t("settingsSubscriptionStatusMonthly") }
    static var settingsSubscriptionStatusWeekly: String { t("settingsSubscriptionStatusWeekly") }
    static var settingsSubscriptionInactive: String { t("settingsSubscriptionInactive") }
    static var settingsUpgradePlan: String { t("settingsUpgradePlan") }

    // Capture validity
    static var contentValidityTitle: String { t("contentValidityTitle") }
    static var contentValiditySummary: String { t("contentValiditySummary") }
    static var contentValidityDaysLabel: String { t("contentValidityDaysLabel") }
    static func contentValidityDaysFormat(_ days: Int) -> String {
        String(format: t("contentValidityDaysFormat"), days)
    }
    static var contentValidityPermanent: String { t("contentValidityPermanent") }
    static var contentValidityNeverExpires: String { t("contentValidityNeverExpires") }
    static func contentValidityLabel(days: Int) -> String {
        if AppConfig.isPermanentCaptureValidity(days) {
            return contentValidityPermanent
        }
        return contentValidityDaysFormat(days)
    }
    static var contentValidityMaxDays: String { t("contentValidityMaxDays") }
    static var contentValidityConfirm: String { t("contentValidityConfirm") }
    static var captureTakePhoto: String { t("captureTakePhoto") }
    static var captureTakeVideo: String { t("captureTakeVideo") }
    static var captureRecordAudio: String { t("captureRecordAudio") }
    static var captureAddMenu: String { t("captureAddMenu") }
    static var captureBurstHint: String { t("captureBurstHint") }
    static func captureBurstCount(_ count: Int) -> String {
        String(format: t("captureBurstCount"), count)
    }
    static func captureBurstDone(_ count: Int) -> String {
        String(format: t("captureBurstDone"), count)
    }
    static var captureVideoSessionHint: String { t("captureVideoSessionHint") }
    static func captureVideoClipCount(_ count: Int) -> String {
        String(format: t("captureVideoClipCount"), count)
    }
    static var settingsManageSubscription: String { t("settingsManageSubscription") }
    static var settingsSubscriptionSummary: String { t("settingsSubscriptionSummary") }
    static var settingsRestoreSuccess: String { t("settingsRestoreSuccess") }
    static var settingsRestoreNotFound: String { t("settingsRestoreNotFound") }
    static var lockStorefrontTitle: String { t("lockStorefrontTitle") }
    static var lockStorefrontSubtitle: String { t("lockStorefrontSubtitle") }
    static var lockStorefrontCTA: String { t("lockStorefrontCTA") }
    static var subscriptionRequired: String { t("subscriptionRequired") }

    // Setup
    static var setupTitle: String { t("setupTitle") }
    static var setupEnterPassword: String { t("setupEnterPassword") }
    static var setupConfirmPassword: String { t("setupConfirmPassword") }
    static var setupPasswordStrength: String { t("setupPasswordStrength") }
    static var setupWeak: String { t("setupWeak") }
    static var setupModerate: String { t("setupModerate") }
    static var setupStrong: String { t("setupStrong") }
    static var setupMismatch: String { t("setupMismatch") }
    static var setupButton: String { t("setupButton") }

    // Unlock
    static var unlockTitle: String { t("unlockTitle") }
    static var unlockEnterPassword: String { t("unlockEnterPassword") }
    static var unlockButton: String { t("unlockButton") }
    static var unlockWrongPassword: String { t("unlockWrongPassword") }
    static var biometricUnlock: String { t("biometricUnlock") }
    static var unlockRetrySoon: String { t("unlockRetrySoon") }

    // Gallery
    static var allFiles: String { t("allFiles") }
    static var albums: String { t("albums") }
    static var galleryPlaceholder: String { t("galleryPlaceholder") }
    static var galleryEmptyHint: String { t("galleryEmptyHint") }
    static var albumsPlaceholder: String { t("albumsPlaceholder") }
    static var createAlbumTitle: String { t("createAlbumTitle") }
    static var renameAlbumTitle: String { t("renameAlbumTitle") }
    static var createAlbumPlaceholder: String { t("createAlbumPlaceholder") }
    static var selectAlbumTitle: String { t("selectAlbumTitle") }
    static var selectImportDestinationTitle: String { t("selectImportDestinationTitle") }
    static var selectImportDestinationHint: String { t("selectImportDestinationHint") }
    static var importLabel: String { t("importLabel") }
    static var newAlbum: String { t("newAlbum") }
    static var filterAll: String { t("filterAll") }
    static var filterPhotos: String { t("filterPhotos") }
    static var filterVideos: String { t("filterVideos") }
    static var filterAudio: String { t("filterAudio") }
    static var filterPicker: String { t("filterPicker") }
    /// Apple-Photos-style subtitle: "8 个项目" / "8 items" / "8 éléments".
    static func galleryPhotoCount(_ count: Int) -> String {
        String(format: t("galleryPhotoCount"), count)
    }

    // Import
    static var importNewFilesTitle: String { t("importNewFilesTitle") }
    static var importNewFilesDescription: String { t("importNewFilesDescription") }
    static var photoPickerTabPhotos: String { t("photoPickerTabPhotos") }
    static var photoPickerTabCollections: String { t("photoPickerTabCollections") }
    static func importActionWithCount(_ count: Int) -> String {
        String(format: t("importActionWithCount"), count)
    }
    static func photoPickerAlbumCount(_ count: Int) -> String {
        String(format: t("photoPickerAlbumCount"), count)
    }
    static func photoPickerSelectedCount(_ count: Int) -> String {
        String(format: t("photoPickerSelectedCount"), count)
    }
    static var photoPickerEmptyTitle: String { t("photoPickerEmptyTitle") }
    static var photoPickerEmptyMessage: String { t("photoPickerEmptyMessage") }
    static var photoPickerLoadFailedTitle: String { t("photoPickerLoadFailedTitle") }
    static var photoPickerLoadFailedMessage: String { t("photoPickerLoadFailedMessage") }
    static var photoPickerPermissionTitle: String { t("photoPickerPermissionTitle") }
    static var photoPickerPermissionMessage: String { t("photoPickerPermissionMessage") }
    static var photoPickerOpenSettings: String { t("photoPickerOpenSettings") }
    static var photoPickerRequestAccess: String { t("photoPickerRequestAccess") }
    static var photoPickerUntitledAlbum: String { t("photoPickerUntitledAlbum") }
    static var importRestoreTitle: String { t("importRestoreTitle") }
    static var importRestoreDescription: String { t("importRestoreDescription") }
    static var importDeleteWarning: String { t("importDeleteWarning") }
    static var importing: String { t("importing") }

    // Asset task overlay
    static var assetTaskPreparing: String { t("assetTaskPreparing") }
    static var assetTaskImportTitle: String { t("assetTaskImportTitle") }
    static var assetTaskExportTitle: String { t("assetTaskExportTitle") }
    static var assetTaskDeleteTitle: String { t("assetTaskDeleteTitle") }
    static var assetTaskImportSubtitle: String { t("assetTaskImportSubtitle") }
    static var assetTaskExportSubtitle: String { t("assetTaskExportSubtitle") }
    static var assetTaskDeleteSubtitle: String { t("assetTaskDeleteSubtitle") }
    static func assetTaskProgress(current: Int, total: Int) -> String {
        String(format: t("assetTaskProgress"), current, total)
    }
    static var assetTaskMinimizedImport: String { t("assetTaskMinimizedImport") }
    static var assetTaskMinimizedExport: String { t("assetTaskMinimizedExport") }
    static var assetTaskMinimizedDelete: String { t("assetTaskMinimizedDelete") }
    static var assetTaskMinimize: String { t("assetTaskMinimize") }
    static var assetTaskFailedTitle: String { t("assetTaskFailedTitle") }

    // Multi-select
    static var selectAll: String { t("selectAll") }
    static var deselectAll: String { t("deselectAll") }
    static var selectItems: String { t("selectItems") }
    static var select: String { t("select") }
    static var selectedCount: String { t("selectedCount") }
    static var selectedCountFormat: String { t("selectedCountFormat") }
    static var move: String { t("move") }
    static var share: String { t("share") }
    static var complete: String { t("complete") }
    static var confirm: String { t("confirm") }
    static var importFromFiles: String { t("importFromFiles") }
    static var takePhoto: String { t("takePhoto") }
    static var recordAudio: String { t("recordAudio") }
    static var addToAlbum: String { t("addToAlbum") }
    static var removeFromAlbum: String { t("removeFromAlbum") }
    static var pin: String { t("pin") }
    static var unpin: String { t("unpin") }
    static var remove: String { t("remove") }
    static var filesShortcut: String { t("filesShortcut") }

    // Delete / Export
    static var deleteConfirm: String { t("deleteConfirm") }
    static var files: String { t("files") }
    static var exporting: String { t("exporting") }
    static var deleting: String { t("deleting") }
    static var exportResult: String { t("exportResult") }
    static var exportFailedRetry: String { t("exportFailedRetry") }
    static var exportNoPermission: String { t("exportNoPermission") }
    static var exportSavedToPhotos: String { t("exportSavedToPhotos") }
    static var shareFileFailed: String { t("shareFileFailed") }
    static var originalsNotDeleted: String { t("originalsNotDeleted") }
    static var importCancelled: String { t("importCancelled") }
    static func deletedFromVaultCount(_ count: Int) -> String {
        String(format: t("deletedFromVaultCount"),  count)
    }
    static func deletedFromPhotosCount(_ count: Int) -> String {
        String(format: t("deletedFromPhotosCount"),  count)
    }
    static func importPartialResult(success: Int, failure: Int) -> String {
        String(format: t("importPartialResult"), success, failure)
    }
    static func importSuccessCount(_ count: Int) -> String {
        String(format: t("importSuccessCount"),  count)
    }
    static func importCancelledCount(_ count: Int) -> String {
        String(format: t("importCancelledCount"),  count)
    }
    static func exportPartialResult(success: Int, failure: Int) -> String {
        String(format: t("exportPartialResult"), success, failure)
    }

    // Viewer
    static var details: String { t("details") }
    static var fileName: String { t("fileName") }
    static var importDate: String { t("importDate") }
    static var fileType: String { t("fileType") }
    static var fileSize: String { t("fileSize") }
    static var lastModified: String { t("lastModified") }
    static var playbackSpeed: String { t("playbackSpeed") }
    static var more: String { t("more") }
    static var tags: String { t("tags") }
    static var addNote: String { t("addNote") }
    static var moveTo: String { t("moveTo") }
    static var slideshow: String { t("slideshow") }
    static var setAlbumCover: String { t("setAlbumCover") }
    static var edit: String { t("edit") }
    static var videoBadge: String { t("videoBadge") }
    static var audioBadge: String { t("audioBadge") }
    static var audioTrimHint: String { t("audioTrimHint") }
    static var audioTrimStart: String { t("audioTrimStart") }
    static var audioTrimEnd: String { t("audioTrimEnd") }
    static var audioEditModeTrim: String { t("audioEditModeTrim") }
    static var audioEditModeReplace: String { t("audioEditModeReplace") }
    static var audioReplaceHint: String { t("audioReplaceHint") }
    static var audioReplaceStart: String { t("audioReplaceStart") }
    static var audioReplaceEnd: String { t("audioReplaceEnd") }
    static var audioReplaceRecordHint: String { t("audioReplaceRecordHint") }
    static var audioReplaceRangeTooShort: String { t("audioReplaceRangeTooShort") }
    static var audioUndoEdit: String { t("audioUndoEdit") }
    static var audioPreviewScrubHint: String { t("audioPreviewScrubHint") }
    static var audioWaveformEditHint: String { t("audioWaveformEditHint") }
    static var audioHandleFineAdjustHint: String { t("audioHandleFineAdjustHint") }
    static func audioPreviewSelectionRange(_ start: String, _ end: String) -> String {
        String(format: t("audioPreviewSelectionRange"), start, end)
    }
    static func audioSelectionDuration(_ duration: String) -> String {
        String(format: t("audioSelectionDuration"), duration)
    }
    /// VoiceOver label for the video duration badge, e.g. "Video, 14 seconds".
    static func videoDurationAccessibility(_ seconds: Double) -> String {
        let rounded = Int(seconds.rounded())
        return String(format: t("videoDurationAccessibility"), rounded)
    }

    // Settings
    static var settings: String { t("settings") }
    static var themeSystem: String { t("themeSystem") }
    static var themeLight: String { t("themeLight") }
    static var themeDark: String { t("themeDark") }
    static var startPage: String { t("startPage") }
    static var changePassword: String { t("changePassword") }
    static var leakAttemptScreenshotTitle: String { t("leakAttemptScreenshotTitle") }
    static var leakAttemptScreenshotMessage: String { t("leakAttemptScreenshotMessage") }
    static var leakAttemptScreenRecordingTitle: String { t("leakAttemptScreenRecordingTitle") }
    static var leakAttemptScreenRecordingMessage: String { t("leakAttemptScreenRecordingMessage") }
    static var decoyPassword: String { t("decoyPassword") }
    static var decoyPasswordSummary: String { t("decoyPasswordSummary") }
    static var decoyPasswordStatus: String { t("decoyPasswordStatus") }
    static var decoyPasswordConfigured: String { t("decoyPasswordConfigured") }
    static var decoyPasswordNotConfigured: String { t("decoyPasswordNotConfigured") }
    static var decoyPasswordSet: String { t("decoyPasswordSet") }
    static var decoyPasswordChange: String { t("decoyPasswordChange") }
    static var decoyPasswordRemove: String { t("decoyPasswordRemove") }
    static var decoyPasswordRemoveConfirm: String { t("decoyPasswordRemoveConfirm") }
    static var decoyPasswordEnter: String { t("decoyPasswordEnter") }
    static var decoyPasswordConfirm: String { t("decoyPasswordConfirm") }
    static var decoyPasswordCurrent: String { t("decoyPasswordCurrent") }
    static var decoyPasswordNew: String { t("decoyPasswordNew") }
    static var decoyPasswordMismatch: String { t("decoyPasswordMismatch") }
    static var decoyPasswordSameAsPrimary: String { t("decoyPasswordSameAsPrimary") }
    static var decoyPasswordSetSuccess: String { t("decoyPasswordSetSuccess") }

    // Password recovery (security questions)
    static var recoveryTitle: String { t("recoveryTitle") }
    static var recoveryForgotPassword: String { t("recoveryForgotPassword") }
    static var recoveryQuestion: String { t("recoveryQuestion") }
    static var recoveryAnswer: String { t("recoveryAnswer") }
    static var recoveryAnswerPlaceholder: String { t("recoveryAnswerPlaceholder") }
    static var recoveryConfirmAnswer: String { t("recoveryConfirmAnswer") }
    static var recoveryRescueEmailOptional: String { t("recoveryRescueEmailOptional") }
    static var recoveryRescueEmailPlaceholder: String { t("recoveryRescueEmailPlaceholder") }
    static var recoveryRescueEmailHint: String { t("recoveryRescueEmailHint") }
    static var recoveryRescueEmailConfigured: String { t("recoveryRescueEmailConfigured") }
    static var recoverySave: String { t("recoverySave") }
    static var recoveryUpdate: String { t("recoveryUpdate") }
    static var recoveryRemove: String { t("recoveryRemove") }
    static var recoveryRemoveConfirm: String { t("recoveryRemoveConfirm") }
    static var recoverySaveSuccess: String { t("recoverySaveSuccess") }
    static var recoverySetNewPassword: String { t("recoverySetNewPassword") }
    static var recoveryResetPassword: String { t("recoveryResetPassword") }
    static var recoveryNotConfigured: String { t("recoveryNotConfigured") }
    static var recoveryNotConfiguredTitle: String { t("recoveryNotConfiguredTitle") }
    static var recoveryNotConfiguredMessage: String { t("recoveryNotConfiguredMessage") }
    static var recoveryWrongAnswer: String { t("recoveryWrongAnswer") }
    static var recoveryAnswerRequired: String { t("recoveryAnswerRequired") }
    static var recoveryQuestionRequired: String { t("recoveryQuestionRequired") }
    static var recoveryTemporarilyLocked: String { t("recoveryTemporarilyLocked") }
    static func recoveryLockout(_ minutes: Int) -> String {
        String(format: t("recoveryLockout"),  minutes)
    }
    static var recoverySecurityWarning: String { t("recoverySecurityWarning") }
    static var recoveryQuestionElementaryTeacher: String { t("recoveryQuestionElementaryTeacher") }
    static var recoveryQuestionFirstPet: String { t("recoveryQuestionFirstPet") }
    static var recoveryQuestionMotherMaiden: String { t("recoveryQuestionMotherMaiden") }
    static var recoveryQuestionBirthCity: String { t("recoveryQuestionBirthCity") }
    static var recoveryQuestionCustom: String { t("recoveryQuestionCustom") }
    static var recoveryCustomQuestionPlaceholder: String { t("recoveryCustomQuestionPlaceholder") }
    static var biometricUnlockSetting: String { t("biometricUnlockSetting") }
    static var biometricUnlockFaceID: String { t("biometricUnlockFaceID") }
    static var biometricUnlockTouchID: String { t("biometricUnlockTouchID") }
    static var biometricUnlockOpticID: String { t("biometricUnlockOpticID") }
    static var biometricSettingFaceID: String { t("biometricSettingFaceID") }
    static var biometricSettingTouchID: String { t("biometricSettingTouchID") }
    static var biometricSettingOpticID: String { t("biometricSettingOpticID") }
    static var biometricNotAvailable: String { t("biometricNotAvailable") }
    static var autoLock: String { t("autoLock") }
    static var timeoutImmediately: String { t("timeoutImmediately") }
    static var timeoutOneMinute: String { t("timeoutOneMinute") }
    static var timeoutTwoMinutes: String { t("timeoutTwoMinutes") }
    static var timeoutFiveMinutes: String { t("timeoutFiveMinutes") }
    static var timeoutTenMinutes: String { t("timeoutTenMinutes") }
    static var timeoutNever: String { t("timeoutNever") }
    static var backup: String { t("backup") }
    static var backupSummary: String { t("backupSummary") }
    static var restoreBackup: String { t("restoreBackup") }
    static var accessibilityShowPassword: String { t("accessibilityShowPassword") }
    static var accessibilityHidePassword: String { t("accessibilityHidePassword") }
    static var deleteImported: String { t("deleteImported") }
    static var deleteImportedSummary: String { t("deleteImportedSummary") }
    static var deleteExported: String { t("deleteExported") }
    static var deleteExportedSummary: String { t("deleteExportedSummary") }
    static var resetVault: String { t("resetVault") }
    static var resetVaultSummary: String { t("resetVaultSummary") }
    static var resetConfirm: String { t("resetConfirm") }
    static var feedback: String { t("feedback") }
    static var about: String { t("about") }
    static var aboutTagline: String { t("aboutTagline") }
    static var version: String { t("version") }
    static var categoryApp: String { t("categoryApp") }
    static var categorySecurity: String { t("categorySecurity") }
    static var categoryAdvanced: String { t("categoryAdvanced") }
    static var categoryAdvancedSummary: String { t("categoryAdvancedSummary") }

    // Private transfer (WebRTC P2P)
    static var privateTransferTitle: String { t("privateTransferTitle") }
    static var privateTransferSummary: String { t("privateTransferSummary") }
    static var privateTransferReceive: String { t("privateTransferReceive") }
    static var privateTransferSend: String { t("privateTransferSend") }
    static var privateTransferStop: String { t("privateTransferStop") }
    static var privateTransferIdle: String { t("privateTransferIdle") }
    static var privateTransferStatus: String { t("privateTransferStatus") }
    static var privateTransferActions: String { t("privateTransferActions") }
    static var privateTransferQRCode: String { t("privateTransferQRCode") }
    static var privateTransferScanQR: String { t("privateTransferScanQR") }
    static var privateTransferScanOfferQR: String { t("privateTransferScanOfferQR") }
    static var privateTransferScanAnswer: String { t("privateTransferScanAnswer") }
    static var privateTransferShowOfferQR: String { t("privateTransferShowOfferQR") }
    static var privateTransferShowAnswerQR: String { t("privateTransferShowAnswerQR") }
    static var privateTransferSenderHint: String { t("privateTransferSenderHint") }
    static var privateTransferPreparing: String { t("privateTransferPreparing") }
    static var privateTransferConnecting: String { t("privateTransferConnecting") }
    static var privateTransferConnected: String { t("privateTransferConnected") }
    static var privateTransferSending: String { t("privateTransferSending") }
    static var privateTransferReceiving: String { t("privateTransferReceiving") }
    static var privateTransferComplete: String { t("privateTransferComplete") }
    static var privateTransferReceived: String { t("privateTransferReceived") }
    static func privateTransferReceivedCount(_ count: Int) -> String {
        String(format: t("privateTransferReceivedCount"), count)
    }
    static var privateTransferPickFile: String { t("privateTransferPickFile") }
    static var privateTransferHowToTitle: String { t("privateTransferHowToTitle") }
    static var privateTransferSendStep1: String { t("privateTransferSendStep1") }
    static var privateTransferSendStep2: String { t("privateTransferSendStep2") }
    static var privateTransferSendStep3: String { t("privateTransferSendStep3") }
    static var privateTransferReceiveStep1: String { t("privateTransferReceiveStep1") }
    static var privateTransferReceiveStep2: String { t("privateTransferReceiveStep2") }
    static var privateTransferReceiveStep3: String { t("privateTransferReceiveStep3") }
    static var privateTransferSelectVault: String { t("privateTransferSelectVault") }
    static var privateTransferNoFilesSelected: String { t("privateTransferNoFilesSelected") }
    static var privateTransferQrFailed: String { t("privateTransferQrFailed") }
    static func privateTransferSelectedCount(_ count: Int) -> String {
        String(format: t("privateTransferSelectedCount"), count)
    }
    static var privateTransferConnectionTimeout: String { t("privateTransferConnectionTimeout") }
    static var privateTransferInvalidQR: String { t("privateTransferInvalidQR") }
    static var privateTransferExpiredQR: String { t("privateTransferExpiredQR") }
    static var privateTransferChecksumFailed: String { t("privateTransferChecksumFailed") }
    static var privateTransferToolbar: String { t("privateTransferToolbar") }
    static var privateTransferBackgroundHint: String { t("privateTransferBackgroundHint") }
    static var privateTransferDiscovering: String { t("privateTransferDiscovering") }
    static var privateTransferSelectPeer: String { t("privateTransferSelectPeer") }
    static var privateTransferFallbackQR: String { t("privateTransferFallbackQR") }
    static var privateTransferNativeConnected: String { t("privateTransferNativeConnected") }
    static var privateTransferReceiveWaitingNative: String { t("privateTransferReceiveWaitingNative") }
    static var privateTransferReceiveScanHint: String { t("privateTransferReceiveScanHint") }
    static var privateTransferScanInvite: String { t("privateTransferScanInvite") }
    static var privateTransferModeNative: String { t("privateTransferModeNative") }
    static var privateTransferModeWebrtc: String { t("privateTransferModeWebrtc") }
    static var categoryOther: String { t("categoryOther") }
    static var appearance: String { t("appearance") }
    static var videoSection: String { t("videoSection") }
    static var videoMute: String { t("videoMute") }
    static var videoLoop: String { t("videoLoop") }
    static var videoVolumeHint: String { t("videoVolumeHint") }
    static var videoPlayback: String { t("videoPlayback") }
    static var videoPause: String { t("videoPause") }
    static var videoPlay: String { t("videoPlay") }
    static var videoAudioOn: String { t("videoAudioOn") }
    static var videoAudioOff: String { t("videoAudioOff") }
    static var viewerShowControls: String { t("viewerShowControls") }
    static var videoReplay: String { t("videoReplay") }
    static var videoSpeed: String { t("videoSpeed") }
    static var videoSpeed05: String { t("videoSpeed05") }
    static var videoSpeed10: String { t("videoSpeed10") }
    static var videoSpeed15: String { t("videoSpeed15") }
    static var videoSpeed20: String { t("videoSpeed20") }
    static var backupPasswordTitle: String { t("backupPasswordTitle") }
    static var backupPasswordMessage: String { t("backupPasswordMessage") }
    static var restorePasswordTitle: String { t("restorePasswordTitle") }
    static var restorePasswordMessage: String { t("restorePasswordMessage") }
    static var restoreProgressTitle: String { t("restoreProgressTitle") }
    static var restoreSuccess: String { t("restoreSuccess") }
    static var currentPassword: String { t("currentPassword") }
    static var backupSaved: String { t("backupSaved") }
    static var shareBackup: String { t("shareBackup") }
    static var openInFiles: String { t("openInFiles") }
    static var pickZipFromFiles: String { t("pickZipFromFiles") }
    static var noAppBackups: String { t("noAppBackups") }
    static var chooseBackup: String { t("chooseBackup") }
    static var deleteBackup: String { t("deleteBackup") }
    static func backupFailed(_ message: String) -> String {
        String(format: t("backupFailed"),  message)
    }
    static func restoreFailed(_ message: String) -> String {
        String(format: t("restoreFailed"),  message)
    }
    static func backupLocation(_ fileName: String) -> String {
        String(format: t("backupLocation"),  fileName)
    }
    static func appBackupsSection(_ count: Int) -> String {
        String(format: t("appBackupsSection"),  count)
    }
    static func deleteBackupConfirm(_ fileName: String) -> String {
        String(format: t("deleteBackupConfirm"), fileName, cannotUndo)
    }

    // Sort
    static var sortImportDate: String { t("sortImportDate") }
    static var sortFileName: String { t("sortFileName") }
    static var sortSize: String { t("sortSize") }
    static var sortAddedToAlbum: String { t("sortAddedToAlbum") }
    static var sortLastModified: String { t("sortLastModified") }
    static var sortAsc: String { t("sortAsc") }
    static var sortDesc: String { t("sortDesc") }
    static var sort: String { t("sort") }

    // Process
    static var preparing: String { t("preparing") }
    static var aborted: String { t("aborted") }
    static var someFailures: String { t("someFailures") }
    static var deleteOriginalNote: String { t("deleteOriginalNote") }
    static var cannotUndo: String { t("cannotUndo") }

    // Emergency lock
    static var emergencyLock: String { t("emergencyLock") }
    static var emergencyLockEnable: String { t("emergencyLockEnable") }
    static var emergencyLockFlipTitle: String { t("emergencyLockFlipTitle") }
    static var emergencyLockDescription: String { t("emergencyLockDescription") }
    static var emergencyLockFooter: String { t("emergencyLockFooter") }
    static var emergencyLockUnavailable: String { t("emergencyLockUnavailable") }
    static var cameraUnavailable: String { t("cameraUnavailable") }
    static var intrusionAlertNoFrontCamera: String { t("intrusionAlertNoFrontCamera") }

    // Intrusion alert
    static var intrusionAlert: String { t("intrusionAlert") }
    static var intrusionAlertEnable: String { t("intrusionAlertEnable") }
    static var intrusionAlertWhatTitle: String { t("intrusionAlertWhatTitle") }
    static var intrusionAlertDescription: String { t("intrusionAlertDescription") }
    static var intrusionAlertFooter: String { t("intrusionAlertFooter") }
    static var intrusionAlertTestCapture: String { t("intrusionAlertTestCapture") }
    static var intrusionAlertTestSuccess: String { t("intrusionAlertTestSuccess") }
    static var intrusionAlertTestFailed: String { t("intrusionAlertTestFailed") }
    static var intrusionAlertHistory: String { t("intrusionAlertHistory") }
    static var intrusionAlertAttempt: String { t("intrusionAlertAttempt") }
    static var intrusionAlertAttemptNoPhoto: String { t("intrusionAlertAttemptNoPhoto") }
    static var intrusionAlertPhotoUnavailable: String { t("intrusionAlertPhotoUnavailable") }
    static var intrusionAlertPhotoUnavailableHint: String { t("intrusionAlertPhotoUnavailableHint") }
    static var intrusionAlertDetail: String { t("intrusionAlertDetail") }
    static var intrusionAlertTime: String { t("intrusionAlertTime") }
    static var intrusionAlertEmptyTitle: String { t("intrusionAlertEmptyTitle") }
    static var intrusionAlertEmptyMessage: String { t("intrusionAlertEmptyMessage") }
    static var intrusionAlertCameraRequiredTitle: String { t("intrusionAlertCameraRequiredTitle") }
    static var intrusionAlertCameraRequiredMessage: String { t("intrusionAlertCameraRequiredMessage") }
    static var deleteRecord: String { t("deleteRecord") }
    static var deleteRecordConfirm: String { t("deleteRecordConfirm") }
    static var intrusionAlertClearAll: String { t("intrusionAlertClearAll") }
    static var intrusionAlertClearAllConfirm: String { t("intrusionAlertClearAllConfirm") }

    // Share import
    static var shareImportTitle: String { t("shareImportTitle") }
    static func shareImportButton(_ count: Int) -> String {
        String(format: t("shareImportButton"),  count)
    }
    static func shareImportPending(_ count: Int) -> String {
        String(format: t("shareImportPending"),  count)
    }

    // Dialog / workflow copy
    static var keepOriginals: String { t("keepOriginals") }
    static var deleteOriginals: String { t("deleteOriginals") }
    static var keepInVault: String { t("keepInVault") }
    static var deleteFromVault: String { t("deleteFromVault") }
    static var importCompleteTitle: String { t("importCompleteTitle") }
    static func importCompleteMessage(_ count: Int) -> String {
        String(format: t("importCompleteMessage"), count)
    }
    static var exportCompleteTitle: String { t("exportCompleteTitle") }
    static func exportCompleteMessage(_ count: Int) -> String {
        String(format: t("exportCompleteMessage"), count)
    }
    static var btnDeleteOriginals: String { t("btnDeleteOriginals") }
    static var btnKeepOriginals: String { t("btnKeepOriginals") }
    static var btnKeepInVault: String { t("btnKeepInVault") }
    static var btnDeleteFromVault: String { t("btnDeleteFromVault") }
    static var exportResultTitle: String { t("exportResultTitle") }
    static var chooseExportTitle: String { t("chooseExportTitle") }
    static var chooseExportMessage: String { t("chooseExportMessage") }
    static var originalsNotFoundInPhotos: String { t("originalsNotFoundInPhotos") }
    static var resetVaultTitle: String { t("resetVaultTitle") }
    static var resetVaultUnderstand: String { t("resetVaultUnderstand") }
    static var resetVaultClear: String { t("resetVaultClear") }
    static var resetVaultWillDelete: String { t("resetVaultWillDelete") }
    static var resetVaultPasswordHint: String { t("resetVaultPasswordHint") }
    static var importAudioTitle: String { t("importAudioTitle") }
    static var importAudioSubtitle: String { t("importAudioSubtitle") }
    static var importGeneralSubtitle: String { t("importGeneralSubtitle") }
    static var importCameraSubtitle: String { t("importCameraSubtitle") }
    static var importVoiceSubtitle: String { t("importVoiceSubtitle") }
    static var exportToPhotosTitle: String { t("exportToPhotosTitle") }
    static var exportToPhotosSubtitle: String { t("exportToPhotosSubtitle") }
    static var exportShareTitle: String { t("exportShareTitle") }
    static var exportShareSubtitle: String { t("exportShareSubtitle") }
    static var recordingTitle: String { t("recordingTitle") }
    static var recordingInProgress: String { t("recordingInProgress") }
    static var recordingDone: String { t("recordingDone") }
    static var recordingTapStart: String { t("recordingTapStart") }
    static var recordingTooShort: String { t("recordingTooShort") }
    static func recordingFailed(_ message: String) -> String {
        String(format: t("recordingFailed"),  message)
    }

    // What's New
    static func whatsNewTitle(_ version: String) -> String {
        String(format: t("whatsNewTitle"),  version)
    }
    static var whatsNewNav: String { t("whatsNewNav") }

    // Voice recorder / share extension
    static var shareExtensionImporting: String { t("shareExtensionImporting") }
    static var shareExtensionSent: String { t("shareExtensionSent") }
    static var shareExtensionOpenPromptOne: String { t("shareExtensionOpenPromptOne") }
    static func shareExtensionOpenPromptMany(_ count: Int) -> String {
        String(format: t("shareExtensionOpenPromptMany"),  count)
    }
    static func shareExtensionPartialFail(_ count: Int) -> String {
        String(format: t("shareExtensionPartialFail"),  count)
    }
    static func recordingFileName(_ timestamp: String) -> String {
        String(format: t("recordingFileName"),  timestamp)
    }

    // Album detail & media info
    static var deleteAlbum: String { t("deleteAlbum") }
    static var cameraUnavailableTitle: String { t("cameraUnavailableTitle") }
    static var importFailedRetry: String { t("importFailedRetry") }
    static func importSuccessOne() -> String {
        t("importSuccessOne")
    }
    static func removedFromAlbumCount(_ count: Int) -> String {
        String(format: t("removedFromAlbumCount"),  count)
    }
    static var deleteFileConfirm: String { t("deleteFileConfirm") }
    static func deleteMediaConfirm(_ kind: String) -> String {
        String(format: t("deleteMediaConfirm"),  kind)
    }
    static var mediaKindVideo: String { t("mediaKindVideo") }
    static var mediaKindAudio: String { t("mediaKindAudio") }
    static var mediaKindPhoto: String { t("mediaKindPhoto") }
    static var play: String { t("play") }
    static var pause: String { t("pause") }
    static var basicInfo: String { t("basicInfo") }
    static var captureTime: String { t("captureTime") }
    static var shootInfo: String { t("shootInfo") }
    static var location: String { t("location") }
    static var coordinates: String { t("coordinates") }
    static var footprintTitle: String { t("footprintTitle") }
    static var footprintLocationTitle: String { t("footprintLocationTitle") }
    static var footprintLoading: String { t("footprintLoading") }
    static var footprintEmptyTitle: String { t("footprintEmptyTitle") }
    static var footprintEmptyMessage: String { t("footprintEmptyMessage") }
    static var footprintGridEmpty: String { t("footprintGridEmpty") }
    static func footprintClusterCount(_ count: Int) -> String {
        String(format: t("footprintClusterCount"), count)
    }
    static var resolution: String { t("resolution") }
    static var cameraMake: String { t("cameraMake") }
    static var cameraModel: String { t("cameraModel") }
    static var noteSection: String { t("noteSection") }
    static var tagsSection: String { t("tagsSection") }
    static var nameField: String { t("nameField") }
    static var fileNameSection: String { t("fileNameSection") }
    static var extensionKeptHint: String { t("extensionKeptHint") }
    static var slideshowExit: String { t("slideshowExit") }
    static var tagsPlaceholder: String { t("tagsPlaceholder") }
    static var tagsManageHint: String { t("tagsManageHint") }
    static var currentTags: String { t("currentTags") }

    // Album settings
    static var albumSettings: String { t("albumSettings") }
    static var albumName: String { t("albumName") }
    static var deleteExactDuplicates: String { t("deleteExactDuplicates") }
    static var deleteSimilarDuplicates: String { t("deleteSimilarDuplicates") }
    static var moveAlbum: String { t("moveAlbum") }
    static var totalFileSize: String { t("totalFileSize") }
    static var fileCount: String { t("fileCount") }
    static var coverPhoto: String { t("coverPhoto") }
    static var coverPhotoPicker: String { t("coverPhotoPicker") }
    static var scanComplete: String { t("scanComplete") }
    static var deleteComplete: String { t("deleteComplete") }
    static var searching: String { t("searching") }
    static func noDuplicatesFound(_ hint: String) -> String {
        String(format: t("noDuplicatesFound"),  hint)
    }
    static func duplicatesDeleted(_ count: Int, _ hint: String) -> String {
        String(format: t("duplicatesDeleted"),  count,  hint)
    }

    // Duplicate scan
    static var search: String { t("search") }
    static var selectAllDuplicates: String { t("selectAllDuplicates") }
    static var deleteDuplicates: String { t("deleteDuplicates") }
    static func deleteItemsCount(_ count: Int) -> String {
        String(format: t("deleteItemsCount"),  count)
    }
    static var deleteFromVaultTitle: String { t("deleteFromVaultTitle") }
    static func deleteFromVaultMessage(_ count: Int) -> String {
        String(format: t("deleteFromVaultMessage"), count)
    }
    static var deleteExact: String { t("deleteExact") }
    static var deleteSimilar: String { t("deleteSimilar") }
    static var exactOnly: String { t("exactOnly") }
    static var findSimilar: String { t("findSimilar") }
    static var scanningExact: String { t("scanningExact") }
    static var scanningSimilar: String { t("scanningSimilar") }
    static var exactDuplicatesHint: String { t("exactDuplicatesHint") }
    static var similarPhotosHint: String { t("similarPhotosHint") }
    static var exactDuplicatesResult: String { t("exactDuplicatesResult") }
    static var similarPhotosResult: String { t("similarPhotosResult") }

    // Photo editor
    static var editUnsupported: String { t("editUnsupported") }
    static var markup: String { t("markup") }
    static var adjust: String { t("adjust") }
    static var filter: String { t("filter") }
    static var crop: String { t("crop") }
    static var rotate: String { t("rotate") }
    static var clear: String { t("clear") }
    static var revert: String { t("revert") }
    static var horizontal: String { t("horizontal") }
    static var flip: String { t("flip") }
    static var markupEraseHint: String { t("markupEraseHint") }
    static var markupDrawHint: String { t("markupDrawHint") }
    static var cropHint: String { t("cropHint") }
    static var rotateLeft: String { t("rotateLeft") }
    static var rotateRight: String { t("rotateRight") }
    static var trim: String { t("trim") }
    static var penTool: String { t("penTool") }
    static var markerTool: String { t("markerTool") }
    static var eraserTool: String { t("eraserTool") }
    static var filterOriginal: String { t("filterOriginal") }
    static var filterVivid: String { t("filterVivid") }
    static var filterVividWarm: String { t("filterVividWarm") }
    static var filterVividCool: String { t("filterVividCool") }
    static var filterDramatic: String { t("filterDramatic") }
    static var filterDramaticWarm: String { t("filterDramaticWarm") }
    static var filterDramaticCool: String { t("filterDramaticCool") }
    static var filterMono: String { t("filterMono") }
    static var filterSilvertone: String { t("filterSilvertone") }
    static var filterNoir: String { t("filterNoir") }
    static var adjustExposure: String { t("adjustExposure") }
    static var adjustBrilliance: String { t("adjustBrilliance") }
    static var adjustHighlights: String { t("adjustHighlights") }
    static var adjustShadows: String { t("adjustShadows") }
    static var adjustContrast: String { t("adjustContrast") }
    static var adjustBrightness: String { t("adjustBrightness") }
    static var adjustBlackPoint: String { t("adjustBlackPoint") }
    static var adjustSaturation: String { t("adjustSaturation") }
    static var adjustVibrance: String { t("adjustVibrance") }
    static var adjustWarmth: String { t("adjustWarmth") }
    static var adjustTint: String { t("adjustTint") }
    static var cropOriginal: String { t("cropOriginal") }
    static var cropFree: String { t("cropFree") }
    static var cropSquare: String { t("cropSquare") }
    static var editSaveTitle: String { t("editSaveTitle") }
    static var editOverwriteOriginal: String { t("editOverwriteOriginal") }
    static var editSaveAsNew: String { t("editSaveAsNew") }
    static var editSaving: String { t("editSaving") }
    static var editSaveFailed: String { t("editSaveFailed") }
    static var editSavedCopySuffix: String { t("editSavedCopySuffix") }
    static var privacyMask: String { t("privacyMask") }
    static var screenCaptureAudioMutedNotice: String { t("screenCaptureAudioMutedNotice") }
    static var privacyMosaic: String { t("privacyMosaic") }
    static var privacyBlur: String { t("privacyBlur") }
    static var privacyDrawHint: String { t("privacyDrawHint") }

    // Export flow
    static var photosExported: String { t("photosExported") }
    static var chooseAudioExport: String { t("chooseAudioExport") }
    static var skip: String { t("skip") }

    // Crypto / backup errors
    static var encryptionFailed: String { t("encryptionFailed") }
    static var invalidHeader: String { t("invalidHeader") }
    static var invalidPassword: String { t("invalidPassword") }
    static var sessionRequired: String { t("sessionRequired") }
    static var unsupportedVersion: String { t("unsupportedVersion") }
    static var keyDerivationFailed: String { t("keyDerivationFailed") }
    static var noPasswordProtection: String { t("noPasswordProtection") }
    static var invalidBackup: String { t("invalidBackup") }
    static var backupInaccessible: String { t("backupInaccessible") }
    static var iCloudBackupUnavailable: String { t("iCloudBackupUnavailable") }
    static var iCloudBackupDownloadTimedOut: String { t("iCloudBackupDownloadTimedOut") }
    static var backupStorageICloud: String { t("backupStorageICloud") }
    static var backupStorageLocal: String { t("backupStorageLocal") }
    static var backupStillSyncing: String { t("backupStillSyncing") }
    static var backupLocalFileMissing: String { t("backupLocalFileMissing") }
    static var backupChooseDestination: String { t("backupChooseDestination") }
    static var backupToLocal: String { t("backupToLocal") }
    static var backupToICloud: String { t("backupToICloud") }
    static var backupToLocalSummary: String { t("backupToLocalSummary") }
    static var backupToICloudSummary: String { t("backupToICloudSummary") }
    static var restoreBackupSource: String { t("restoreBackupSource") }
    static var restoreSourceLocal: String { t("restoreSourceLocal") }
    static var restoreSourceICloud: String { t("restoreSourceICloud") }
    static var backupDownloading: String { t("backupDownloading") }
    static var backupWaitingToDownload: String { t("backupWaitingToDownload") }
    static var restoreImportHint: String { t("restoreImportHint") }
    static var wrongBackupPassword: String { t("wrongBackupPassword") }

    // Biometrics
    static var biometricEnableReason: String { t("biometricEnableReason") }
    static var biometricCancel: String { t("biometricCancel") }

    static func deleteAlbumConfirmMessage(_ name: String) -> String {
        String(format: t("deleteAlbumConfirmMessage"), name)
    }
    static func deleteDuplicatesConfirmMessage(_ count: Int) -> String {
        String(format: t("deleteDuplicatesConfirmMessage"), count)
    }
    static var resetVaultItemMedia: String { t("resetVaultItemMedia") }
    static var resetVaultItemAlbums: String { t("resetVaultItemAlbums") }
    static var resetVaultItemSecurity: String { t("resetVaultItemSecurity") }
    static var resetVaultItemBackups: String { t("resetVaultItemBackups") }
    static var resetVaultItemPreferences: String { t("resetVaultItemPreferences") }
    static var resetVaultFooter: String { t("resetVaultFooter") }
    static var shareExtensionPleaseWait: String { t("shareExtensionPleaseWait") }
    static var shareExtensionImportFailed: String { t("shareExtensionImportFailed") }
    static var shareExtensionNoRecognizableFiles: String { t("shareExtensionNoRecognizableFiles") }
    static func shareExtensionSentCount(_ count: Int) -> String {
        String(format: t("shareExtensionSentCount"), count)
    }
    static var unsupportedFileType: String { t("unsupportedFileType") }
    static var whatsNewDecoyTitle: String { t("whatsNewDecoyTitle") }
    static var whatsNewDecoyBody: String { t("whatsNewDecoyBody") }
    static var whatsNewPinchTitle: String { t("whatsNewPinchTitle") }
    static var whatsNewPinchBody: String { t("whatsNewPinchBody") }
    static var whatsNewSubscriptionTitle: String { t("whatsNewSubscriptionTitle") }
    static var whatsNewSubscriptionBody: String { t("whatsNewSubscriptionBody") }
    static var whatsNewExportFixesTitle: String { t("whatsNewExportFixesTitle") }
    static var whatsNewExportFixesBody: String { t("whatsNewExportFixesBody") }
    static var whatsNewEmergencyLockTitle: String { t("whatsNewEmergencyLockTitle") }
    static var whatsNewEmergencyLockBody: String { t("whatsNewEmergencyLockBody") }

    // Share extension
    static var done: String { t("done") }
}
