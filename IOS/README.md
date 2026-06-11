# Luban Lock iOS

鲁班锁 iOS 版 — 与 Android 端功能对等的加密私密相册，采用 SwiftUI 原生开发，遵循 Apple Human Interface Guidelines。

## 技术栈

| 组件 | 选型 |
|------|------|
| UI | SwiftUI + iOS 17+ |
| 持久化 | SwiftData |
| 加密 | AES-256-CBC (PKCS7) + PBKDF2-HMAC-SHA256 |
| 生物识别 | LocalAuthentication + Keychain |
| 相册 | Photos / PhotosUI |
| 视频 | AVKit |

## 功能对照（Android → iOS）

| 功能 | 状态 | iOS 说明 |
|------|------|----------|
| 引导页 (3 页) | ✅ | TabView 分页，iOS 风格 |
| 密码设置 / 解锁 | ✅ | SecureField + 密码强度指示 |
| Face ID / Touch ID | ✅ | LocalAuthentication |
| 全部文件网格 | ✅ | LazyVGrid + 大标题导航 |
| 相簿 CRUD | ✅ | List + NavigationStack |
| 导入照片/视频 | ✅ | PhotosPicker |
| 分享扩展导入 | ✅ | Share Extension + App Group |
| 多选 / 删除 / 导出 | ✅ | 底部工具栏 |
| 添加到相簿 / 置顶 | ✅ | |
| 排序 | ✅ | 导入时间、文件名、大小等 |
| 图片/视频查看器 | ✅ | TabView 分页 + AVPlayer |
| 设置（主题/启动页/自动锁定） | ✅ | Form + Picker |
| 修改密码 | ✅ | |
| 备份 / 恢复 | ✅ | `.lubanbackup` 目录格式 |
| 重置保险库 | ✅ | |
| 自动锁定 | ✅ | ScenePhase 后台检测 |
| 截屏保护 | ✅ | privacySensitive |
| 隐藏应用图标 | ⚠️ | iOS 不支持，设置中已说明 |
| 拨号器启动码 | ⚠️ | iOS 不支持，设置中已说明 |
| 加密格式兼容 | ✅ | 与 Android v2 格式一致 |

## 加密兼容性

与 Android 端完全兼容：

- **文件格式**: `[0x02][16-byte IV][AES-CBC ciphertext]`
- **VMK 包装**: PBKDF2-HMAC-SHA256, 100,000 iterations, 256-bit
- **备份格式**: v5 meta.json + 加密文件（Android ZIP 备份需解压后导入）

## 项目结构

```
IOS/
├── LubanLock.xcodeproj      # Xcode 工程（xcodegen 生成）
├── project.yml              # xcodegen 配置
├── LubanLock/
│   ├── App/                 # 入口、路由、Share 处理
│   ├── Core/
│   │   ├── Crypto/          # 加密引擎、Vault、Session
│   │   ├── Models/          # SwiftData 模型
│   │   ├── Configuration/   # AppConfig
│   │   └── Localization/    # 中文字符串
│   ├── Services/            # 文件存储、导入导出、备份
│   ├── Features/            # 各功能页面
│   ├── UI/Theme/            # 品牌色、组件
│   └── Resources/           # Info.plist、Assets
└── LubanLockShareExtension/ # 分享扩展
```

## 开发

### 前置要求

- Xcode 15+（推荐 Xcode 16+）
- iOS 17.0+ 部署目标
- [xcodegen](https://github.com/yonaskolb/XcodeGen)（可选，用于重新生成工程）

### 构建

```bash
cd IOS

# 重新生成 Xcode 工程（修改 project.yml 后）
xcodegen generate

# 在 Xcode 中打开
open LubanLock.xcodeproj
```

1. 在 Xcode 中选择你的 **Development Team**（Signing & Capabilities）
2. 配置 App Group：`group.com.lubanlock.app`（主 App 和 Share Extension 均需启用）
3. 选择模拟器或真机，⌘R 运行

### App Store 审核

- Info.plist 已设置 `ITSAppUsesNonExemptEncryption = true`
- 提交时选择「仅使用标准加密保护用户数据」豁免
- 定位：个人数据隐私保护、安全加密相册

## 品牌

- 主色：`#50C9C3` / `#006A66`
- 应用名：鲁班锁
- Bundle ID：`com.lubanlock.app`
