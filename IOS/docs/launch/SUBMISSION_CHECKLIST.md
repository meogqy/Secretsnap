# SecretSnap — App Store Connect Submission Checklist

解决 ASC "Unable to Add for Review" 的 6 项缺失字段。**每一项都是直接复制粘贴**到 App Store Connect 对应字段。

---

## 🚧 障碍 1：Upload 6.9-inch iPhone Screenshots（必填）

### 解决方案

```bash
cd /Users/qigangye/projects/Secretsnap/iOS
./scripts/capture_appstore_screenshots.sh              # 默认 en
./scripts/capture_appstore_screenshots.sh --all-langs  # 13 种语言
```

输出：`iOS/aso_appstore/6.9/<lang>/01_unlock_hero.png` 等 6 张 (1320×2868 px)。

**为什么是 6.9" 而不是 6.5"？** 根据 Apple Developer 官方文档（2026）：

| 尺寸 | 必需性 |
|---|---|
| **6.9"** (1320×2868) | **必需**（最小尺寸类） |
| 6.5" (1284×2778) | 仅当不提供 6.9" 时必需 |
| 6.3" / 6.1" | 可选，Apple 自动从 6.9" 缩放 |

### ASC 操作步骤

1. 打开 https://appstoreconnect.apple.com → SecretSnap → Version 1.0
2. 左侧 **Previews and Screenshots**
3. 选择 **6.9-inch iPhone Display** 区段
4. 拖入 6 张 PNG（1320×2868）
5. 选主语言版本（English）后，逐个添加其他 12 种语言
6. Apple 自动把 6.9" 截图缩放到 6.5" / 6.3" / 6.1" 设备

---

## 🚧 障碍 2：Set up Content Rights in App Information（必填）

### 解决方案

App Store Connect → 左侧 **App Information** → 滚到 **Content Rights**：

- 是否包含、显示或引用第三方内容？ → **No**
- （如果选 Yes，需要提供版权证明）

如果你的 launch images/screenshots **不**包含 Apple Music、HBO、Netflix 等第三方品牌的视觉素材，选 No。

---

## 🚧 障碍 3：Select a Primary Category（必填）

### 解决方案

App Store Connect → 左侧 **App Information** → **Category**：

- **Primary Category**: **Photo & Video**（你的 app 是私人相册，本质是 photo/video 管理）
- **Secondary Category**（可选）: **Utilities** 或 **Productivity**

---

## 🚧 障碍 4：Respond to Age Rating Questions（必填）

### 解决方案

App Store Connect → 左侧 **App Review** → **Age Rating** → **Start Questionnaire**：

| 问题 | 答案 | 说明 |
|---|---|---|
| Cartoon or Fantasy Violence | No | — |
| Realistic Violence | No | — |
| Sexual Content or Nudity | No | — |
| Profanity or Crude Humor | No | — |
| Alcohol, Tobacco, or Drug Use | No | — |
| Medical/Treatment Information | No | — |
| Gambling | No | — |
| Horror/Fear Themes | No | — |
| Mature/Suggestive Themes | No | — |
| Unrestricted Web Access | No | App 内无浏览器 |
| User-Generated Content | **No** | 用户不发布内容，仅自用 |
| **Infrequent/Mild Medical/Treatment Info** | No | — |
| **Violence in Context** | No | — |

**结果应该是 4+（所有人）**。

---

## 🚧 障碍 5：Admin must provide privacy practices（必填）

### 解决方案

App Store Connect → 左侧 **App Privacy** → **Get Started**：

### 数据类型声明

| 数据类型 | 收集？ | 链接到用户身份？ | 用于追踪？ | 用途 |
|---|---|---|---|---|
| **Purchases** | ✅ Yes | No | No | App Functionality |
| **User Content**（Photos/Videos/Audio） | ✅ Yes | No | No | App Functionality |
| **Identifiers**（Apple User ID） | ✅ Yes | No | No | App Functionality |
| **Contact Info** | No | — | — | — |
| **Financial Info** | No | — | — | — |
| **Health & Fitness** | No | — | — | — |
| **Location** | No | — | — | — |
| **Sensitive Info** | No | — | — | — |
| **Diagnostics** | No | — | — | — |
| **Browsing History** | No | — | — | — |
| **Search History** | No | — | — | — |
| **Usage Data** | No | — | — | — |

### 隐私特性（Privacy Practices）

- 加密：所有数据本地 AES-256 加密
- 用户控制：用户可随时删除所有 vault 数据
- 第三方 SDK：RevenueCat（仅用于订阅验证，不收集用户内容）
- 跟踪：不做任何跨 app / 跨网站跟踪

---

## 🚧 障碍 6（隐含）：Upload Build

> 不在"Unable to Add for Review"列表里，但**没有 build 不能提交**。

### 解决方案

```bash
cd /Users/qigangye/projects/Secretsnap/iOS

# 1. 确认 MARKETING_VERSION 和 CURRENT_PROJECT_VERSION
grep -E "MARKETING_VERSION|CURRENT_PROJECT_VERSION" project.yml
# MARKETING_VERSION: "1.0.0"
# CURRENT_PROJECT_VERSION: "2"   ← 每次提交递增

# 2. 清理旧 build
./scripts/clean_build.sh

# 3. 在 Xcode 中 archive
open SecretSnap.xcodeproj
# Product → Archive (⌘B 不行, 用菜单或 Shift+⌘B)
# 等待 archive 完成 (3-5 分钟)
# 弹出 Organizer → Distribute App
# 选择 "App Store Connect" → "Upload"
# 选 "Automatically manage signing" 或 "Manual signing"
# Upload → 等待处理完成 (5-10 分钟)
```

---

## 📋 完整提交字段填写清单

### Version 1.0 — General

| 字段 | 内容 | 字符数 |
|---|---|---|
| **Promotional Text** | Capture photos & videos in a locked vault on your device. AES-256, zero cloud. Try SecretSnap Pro free for 7 days. | 114/170 |
| **Description** | （见下方完整版本） | ~1650/4000 |
| **Keywords** | `private,photo,vault,encrypt,capture,secure,offline,lock,backup,decoy,faceid,privacy,safe` | 87/100 |
| **Support URL** | https://secretsnap.lubanlock.app/support | — |
| **Marketing URL** | https://secretsnap.lubanlock.app | — |

### URLs（App Information 区域）

| URL 类型 | 值 |
|---|---|
| **Privacy Policy URL** | https://secretsnap.lubanlock.app/privacy |
| **Terms of Service URL** | https://secretsnap.lubanlock.app/terms |
| **Support URL** | https://secretsnap.lubanlock.app/support |
| **Marketing URL** | https://secretsnap.lubanlock.app |

### Description（完整版，直接粘贴）

```markdown
SecretSnap is a private vault for photos, videos, and audio — captured and encrypted locally on your iPhone. Your memories never touch our servers. No account. No cloud sync.

100% ON-DEVICE PRIVACY
• AES-256 encryption for every file in your vault
• Works fully offline — your data stays on this device
• Face ID / Touch ID for quick unlock
• Isolated from the system Photos library

CAPTURE IN THE APP
• Shoot photos, record video, and save voice memos directly into your vault
• Organize with albums, sorting, and filters
• Set capture validity — auto-delete sensitive items after a period you choose
• Export or share decrypted copies only when you decide

ADVANCED SECURITY
• Intrusion Alert — log wrong passwords; optional front-camera snapshot
• Emergency Lock — flip your phone face-down to lock instantly
• Decoy Password (Pro) — a second password opens a separate harmless vault
• Password Recovery — security question backup if you forget your password
• Optional screenshot protection in the app switcher

BACKUP & RESTORE (Pro)
• Encrypted backup files you control (Files, iCloud Drive, or external storage)
• Restore on a new device with your backup password

SECRETSNAP PRO
Subscribe to unlock the full vault:
• In-app capture, gallery, albums, export & editing
• Encrypted backup & restore
• Decoy password, intrusion alerts & emergency lock
• Duplicate scanner & gallery filters

Free: vault password, biometrics, and optional password recovery setup.

Plans: Weekly · Monthly · Annual (7-day free trial where available) · Lifetime
Payment charged to your Apple ID. Subscriptions auto-renew unless cancelled at least 24 hours before the end of the current period.

Website: https://secretsnap.lubanlock.app
Privacy: https://secretsnap.lubanlock.app/privacy
Terms: https://secretsnap.lubanlock.app/terms
Support: https://secretsnap.lubanlock.app/support
```

### What's New in This Version（4000 字符限制）

```markdown
Welcome to SecretSnap!

• AES-256 local encryption for photos, videos & audio
• In-app capture — camera, video & voice memos
• Decoy password & fake vault (Pro)
• Intrusion alerts & emergency lock
• Encrypted backup & restore (Pro)
• SecretSnap Pro subscriptions
```

### Reviewer Notes（App Review Information 区）

```markdown
SecretSnap is a privacy-focused local vault for photos, videos, and audio. All user data is encrypted with AES-256 and stored exclusively on-device. The app does NOT require a login, account, or backend connection to function.

SETUP STEPS FOR REVIEWER
1. Launch the app → onboarding → set any vault password (8+ chars) → confirm.
2. Grant camera, microphone, photo, and Face ID permissions when prompted (used only for in-app capture and unlock).
3. Onboarding → main gallery appears.

TESTING PRO FEATURES (Subscriptions)
Use a Sandbox Apple ID (Settings → Developer → Sandbox Tester) to avoid real charges:
• Tap the Pro badge anywhere → paywall appears with Weekly / Monthly / Annual / Lifetime plans.
• Annual includes a 7-day free trial (auto-renews after trial unless cancelled in Settings → Apple ID → Subscriptions).
• Sandbox subscriptions expire in minutes/hours — perfect for testing.

TESTING ADVANCED SECURITY
• Settings → Security → Intrusion Alert: enable, then enter wrong password 3 times on unlock → check that the alert is logged and (if enabled) a front-camera photo is captured.
• Settings → Security → Emergency Lock: enable, lay phone face-down → vault locks.
• Settings → Security → Decoy Password (Pro): set a second password → log out → enter decoy password → a separate harmless vault opens with sample photos.
• Settings → Security → Password Recovery: set a security question → log out → tap "Forgot password" → answer correctly → reset password.

TESTING BACKUP (Pro)
• Settings → Backup → Create encrypted backup → save to Files / iCloud Drive.
• Log out, log back in → tap "Restore from backup" → select the .snapbackup file → enter backup password → vault restores.

PRIVACY NOTES
• Intrusion Alert's optional front-camera photo is stored ONLY in the app's encrypted vault. It is NEVER uploaded or transmitted.
• Decoy password creates a fully separate vault scope with its own (sample) data; nothing crosses between primary and decoy vaults.
• Camera and microphone usage descriptions are declared in Info.plist.

CONTACT
If anything is unclear, reply to this review submission or email contact.app. We respond within 24 hours.
```

### Sign-in Information（如果需要 Apple ID）

如果你的 Paywall 用的是 **Anonymous User ID**（RevenueCat 默认），且 Sandbox 测试也需要登录 Apple ID，则：

```
Sign-in required: Yes
Apple ID: <your-sandbox-test-account@example.com>
Password: <sandbox-test-password>
```

否则选 **Sign-in not required**。

### Export Compliance

- Does your app use encryption? → **Yes**
- Does your app qualify for any of the exemptions listed in the Category 5, Part 2, Note 4 of the U.S. EAR? → **Yes** （仅 HTTPS + 本地 AES，符合 Category 5 Part 2 Note 4）
- Do you need to submit a CCATS file? → **No**

---

## ✅ 完整提交前最后检查

```bash
# 1. 验证 Secrets.xcconfig 包含有效 API key
cat /Users/qigangye/projects/Secretsnap/iOS/Config/Secrets.xcconfig
# 应该有: REVENUECAT_PRODUCTION_API_KEY = appl_...

# 2. 验证 Info.plist CFBundleIdentifier 和 RevenueCatAPIKey
/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" \
  /Users/qigangye/projects/Secretsnap/iOS/SecretSnap/Resources/Info.plist
/usr/libexec/PlistBuddy -c "Print :RevenueCatAPIKey" \
  /Users/qigangye/projects/Secretsnap/iOS/SecretSnap/Resources/Info.plist

# 3. 验证 4 个 IAP 在 ASC 是 Ready to Submit 或 Approved
# https://appstoreconnect.apple.com → Apps → Secret Snap → Subscriptions / In-App Purchases

# 4. 验证 Paid Applications Agreement 已签署
# https://appstoreconnect.apple.com → Agreements, Tax, and Banking
```

## 🎯 提交顺序

1. ✅ 完成上面 6 项障碍修复
2. ✅ 在 Xcode 中 archive 并 Upload build
3. ✅ 等待 build 处理完成（绿色圆点 + 选择 build）
4. ✅ 点击 **Add for Review**
5. ✅ 提交审核

## ⏱️ 审核时间预估

- 首次提交：通常 24-48 小时
- 后续更新：通常 12-24 小时
- 加急审核：可在 https://developer.apple.com/contact/app-store/?topic=appeal 申请（仅用于被拒申诉）

## 🚨 如果被拒

最常见的被拒原因（按概率）：

1. **Guideline 5.1.1 (Privacy)**：缺少明确的权限说明 → 已在 Info.plist 中解决
2. **Guideline 2.1 (App Completeness)**：截图与实际不符 → 用真实 UI 截图
3. **Guideline 4.0 (Design)**：最小功能问题 → 你的功能完整，应该 OK
4. **Guideline 3.1.2 (Subscriptions)**：订阅必须可恢复 → 你的代码里有 `restorePurchases()`

被拒后回复邮件说明，提供 demo 视频或截图，争取快速通过。
