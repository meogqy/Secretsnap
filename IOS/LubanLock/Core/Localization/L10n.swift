import Foundation

enum L10n {
    // Common
    static let loading = "加载中…"
    static let password = "密码"
    static let delete = "删除"
    static let export = "导出"
    static let error = "出错了，请重试。"
    static let yes = "是"
    static let no = "否"
    static let ok = "确定"
    static let areYouSure = "确定要继续吗？"
    static let cancel = "取消"
    static let create = "创建"
    static let rename = "重命名"
    static let tryAgain = "重试"
    static let `continue` = "继续"
    static let close = "关闭"
    static let abort = "中止"
    static let finished = "已完成"

    // App
    static let appName = "鲁班锁"
    static let tagline = "为你的照片和视频打造的私密空间。"

    // Onboarding
    static let onboardingNext = "下一步"
    static let onboardingFinish = "完成"
    static let onboardingSkip = "跳过"
    static let onboardingSlide1Title = "欢迎使用"
    static let onboardingSlide1Description = "为你的照片打造一个安全的私密空间。"
    static let onboardingSlide2Title = "设置密码"
    static let onboardingSlide2Description = "设置一个安全的密码。鲁班锁将使用这个密码在你的设备上为照片加密。"
    static let onboardingSlide3Title = "开始导入"
    static let onboardingSlide3Description = "将照片导入鲁班锁，妥善保管。\n导入后可以从系统相册中删除原文件。"

    // Setup
    static let setupTitle = "设置你的密码"
    static let setupEnterPassword = "请输入密码"
    static let setupConfirmPassword = "再次输入密码"
    static let setupPasswordStrength = "密码强度："
    static let setupWeak = "弱"
    static let setupModerate = "中等"
    static let setupStrong = "强"
    static let setupMismatch = "两次输入的密码不一致"
    static let setupButton = "创建"

    // Unlock
    static let unlockTitle = "解锁你的私密相册"
    static let unlockEnterPassword = "请输入密码"
    static let unlockButton = "解锁"
    static let unlockWrongPassword = "密码错误"
    static let biometricUnlock = "使用 Face ID 解锁"

    // Gallery
    static let allFiles = "全部文件"
    static let albums = "相簿"
    static let galleryPlaceholder = "相册里还没有任何文件"
    static let albumsPlaceholder = "创建你的第一个相簿"
    static let createAlbumTitle = "新建相簿"
    static let renameAlbumTitle = "重命名相簿"
    static let createAlbumPlaceholder = "例如：旅行"
    static let selectAlbumTitle = "选择相簿"
    static let importLabel = "导入"
    static let newAlbum = "新建相簿"

    // Import
    static let importNewFilesTitle = "导入新文件"
    static let importNewFilesDescription = "从系统相册中导入照片和视频。"
    static let importRestoreTitle = "恢复备份"
    static let importRestoreDescription = "从鲁班锁备份恢复，文件会合并到现有相册中。"
    static let importDeleteWarning = "导入后将删除原文件"
    static let importing = "正在导入文件"

    // Multi-select
    static let selectAll = "全选"
    static let selectedCount = "已选中"
    static let addToAlbum = "添加到相簿"
    static let removeFromAlbum = "从相簿移除"
    static let pin = "置顶"
    static let unpin = "取消置顶"

    // Delete / Export
    static let deleteConfirm = "确定要删除"
    static let files = "个文件吗？"
    static let exporting = "正在导出…"
    static let deleting = "正在删除…"

    // Viewer
    static let details = "详细信息"
    static let fileName = "文件名"
    static let importDate = "导入时间"
    static let fileType = "文件类型"
    static let fileSize = "文件大小"
    static let lastModified = "修改时间"
    static let playbackSpeed = "播放速度"

    // Settings
    static let settings = "设置"
    static let themeSystem = "跟随系统"
    static let themeLight = "浅色"
    static let themeDark = "深色"
    static let startPage = "启动页"
    static let allowScreenshots = "允许截屏"
    static let allowScreenshotsSummary = "允许在近期任务中截屏。修改后需重启应用。"
    static let changePassword = "修改密码"
    static let biometricUnlockSetting = "生物识别解锁"
    static let biometricNotAvailable = "当前设备不支持生物识别解锁"
    static let autoLock = "自动锁定"
    static let timeoutImmediately = "立即"
    static let timeoutOneMinute = "1 分钟"
    static let timeoutTwoMinutes = "2 分钟"
    static let timeoutFiveMinutes = "5 分钟"
    static let timeoutTenMinutes = "10 分钟"
    static let timeoutNever = "从不"
    static let backup = "备份"
    static let backupSummary = "为你的保险库创建一份加密备份"
    static let deleteImported = "导入后删除原文件"
    static let deleteImportedSummary = "导入完成后自动删除系统相册中的原文件"
    static let deleteExported = "导出后删除原件"
    static let deleteExportedSummary = "导出到系统相册后自动从保险库中删除原件"
    static let resetVault = "重置保险库"
    static let resetVaultSummary = "清空全部数据并重置密码"
    static let resetConfirm = "确定要重置保险库吗？所有数据将无法恢复！"
    static let feedback = "意见反馈"
    static let about = "关于鲁班锁"
    static let aboutTagline = "为你的照片和视频打造的私密空间。"
    static let version = "版本"
    static let categoryApp = "应用"
    static let categorySecurity = "安全"
    static let categoryAdvanced = "高级"
    static let categoryAdvancedSummary = "请谨慎操作"
    static let categoryOther = "其他"
    static let appearance = "外观主题"

    // Sort
    static let sortImportDate = "导入时间"
    static let sortFileName = "文件名"
    static let sortSize = "文件大小"
    static let sortAddedToAlbum = "添加到相簿"
    static let sortLastModified = "修改时间"
    static let sortAsc = "升序"
    static let sortDesc = "降序"
    static let sort = "排序"

    // Process
    static let preparing = "准备中…"
    static let aborted = "已中止"
    static let someFailures = "部分项目处理失败"

    // iOS specific
    static let hideAppNotAvailable = "iOS 不支持隐藏应用图标，可使用屏幕使用时间限制访问"
    static let dialCodeNotAvailable = "iOS 不支持拨号器启动码"
    static let deleteOriginalNote = "删除原文件需要系统确认"
}
