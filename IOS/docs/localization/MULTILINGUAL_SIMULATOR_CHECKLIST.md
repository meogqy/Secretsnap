# 多语言适配检查清单（Simulator 手动冒烟）

在 Xcode Simulator 中切换系统语言，按本清单逐项验证。建议每次发版前至少跑完 **P0 语言**（`de`、`fr`、`zh-Hans`、`ja`）+ **英文基准**。

> **12 种 LTR 语言**：`en` `zh-Hans` `zh-Hant` `ja` `ko` `de` `fr` `es` `pt` `it` `ru` `vi`。不含 RTL 及已下线语种（`th` `tr` `nl` `id` 等）。App 固定 `layoutDirection = .leftToRight`。

---

## 0. 测试前准备

### 切换 Simulator 语言

1. **Settings → General → Language & Region → iPhone Language**
2. 选择目标语言 → **Change to …** → 冷启动 SecretSnap

### 推荐测试矩阵

| 优先级 | 语言 | iOS 代码 | 关注点 |
|--------|------|----------|--------|
| P0 | 德语 | `de` | 长复合词、按钮截断 |
| P0 | 法语 | `fr` | Settings 行尾文案 |
| P0 | 简体中文 | `zh-Hans` | CJK 字号 |
| P0 | 繁体中文 | `zh-Hant` | 台港用语、字形 |
| P0 | 日语 | `ja` | 混排、纵向空间 |
| P1 | 英语 | `en` | 基准 |
| P1 | 韩语 | `ko` | 与日语类似 |
| P2 | 其余 5 种 | `es` `pt` `it` `ru` `vi` | 抽样 |

### Debug 模式

| 启动参数 | 效果 |
|----------|------|
| `-L10nDebug` | 未翻译 Key → `⚠️[keyName]` |
| `-L10nPseudo` | 文案包裹 `【~~~ … ~~~】` 测布局（`~` 为 ASCII，勿与缺字形 `◆` 混淆） |

---

## 1. 布局完整性（`de` / `fr` / `-L10nPseudo`）

- [ ] 按钮无不可读截断
- [ ] Alert / Sheet 无需横向滚动
- [ ] Settings 行：主标签与右侧状态不重叠
- [ ] Dynamic Type 最大档主流程可用
- [ ] 布局始终 LTR（返回在左）

### 分屏检查点

Onboarding、Paywall、Setup/Unlock、Gallery、多选底栏、Albums、导入/导出 Sheet、查看器/编辑器、Settings、安全功能、Share 导入 Dialog。

---

## 2. Raw Key 扫描

- [ ] 核心链路无 camelCase Raw Key（`paywallTitle` 等）
- [ ] `-L10nDebug` 下无 `⚠️[...]`

核心 8 步：Onboarding→Paywall → Setup → 导入 → 编辑导出 → Paywall → Settings → 删除确认 → 错误密码 Unlock。

---

## 3. 伪本地化（`-L10nPseudo`）

- [ ] Tier 2 文案均有 `【~` 包裹
- [ ] 无严重截断

---

## 4. 发版签字表

| 项目 | 结果 |
|------|------|
| de/fr 布局 | ☐ Pass ☐ Fail |
| zh-Hans / zh-Hant / ja | ☐ Pass ☐ Fail |
| 12 语言 Raw Key | ☐ Pass ☐ Fail |
| -L10nPseudo | ☐ Pass ☐ Fail |
| LocalizationCoverageTests | ☐ Pass ☐ Fail |

---

## 5. 字体与「◆」乱码排查

| 现象 | 原因 | 处理 |
|------|------|------|
| 全文出现 `【~~~…~~~】` 或大量 `~` | **伪本地化** `-L10nPseudo` 已开启 | Settings → Advanced → Localization Debug → **Off**；或移除 Scheme 启动参数后冷启动 |
| 仅品牌名「SecretSnap」处为方块 | **Lobster** 仅含拉丁字母 | 已自动回退系统字体；非拉丁品牌名勿用 Lobster |
| 正文 CJK/俄语/越南语为 `◆` 或 tofu | 某处强制 `.custom()` / `fontFamily` 无 fallback | 正文应使用系统/Material 默认字体（见下） |
| 泰语 `th` | 已下线，不在 12 语言矩阵 | 勿用 `values-th` 或旧构建验证 |

**正确字体策略**

- **iOS 正文**：`.font(.headline)` / `.font(.body)` / `.system(...)` — San Francisco 自动 fallback 到 PingFang、Hiragino、Apple SD Gothic Neo 等。
- **Android 正文**：`MaterialTheme.typography.*` — Roboto + Noto 族系统 fallback。
- **品牌装饰字**：仅 `AppName` / `AppNameView`；含非拉丁字符时自动切系统字体。

**验证步骤**：关闭 L10n Debug → Simulator 切 `ja` / `ko` / `ru` / `vi` → 冷启动 → Onboarding / Settings 无 `◆`。

---

| 文件 | 作用 |
|------|------|
| `localization_config.py` | 12 语言单一配置源 |
| `LocalizationManager.layoutDirection` | 全局 LTR |
| `LocalizationDebugMode.swift` | Debug 启动参数 |
| `LocalizationScreenshotUITests.swift` | 12 语言自动截图 + Vision OCR 校验 |

### 自动截图页面清单（`LocalizationScreenshotUITests`）

每语种约 28–30 张，命名 `<locale>_<page>.png`：

| 页面 key | 路径 |
|----------|------|
| `onboarding_01`–`03` | 引导三屏 |
| `paywall` | Onboarding 后订阅页 |
| `setup` | 创建密码 |
| `gallery_subscribe_gate` | 非 Premium 拦截 |
| `gallery_empty` / `import_menu` | 相册空态 + 导入菜单 |
| `albums` | 相册 Tab |
| `settings` | 设置首页 |
| `security_decoy` | 诱饵密码详情 |
| `security_intrusion` | 入侵警报 |
| `security_emergency` | 紧急锁定 |
| `change_password_sheet` | 修改密码 Sheet |
| `about` | 关于页 |
| `security_recovery` | 密保问题设置 |
| `backup_password_sheet` | 备份密码 Sheet |
| `restore_picker_sheet` | 恢复备份选择 |
| `reset_vault_sheet` | 重置保险库警告 |
| `restore_password_sheet` | 恢复备份密码 Sheet（`-UITestShowRestorePassword`） |
| `settings_subscription_premium` / `settings_subscription_free` | 订阅区块（Premium / 免费） |
| `paywall_from_settings` | 设置 → 升级方案 → Paywall |
| `unlock_forgot_visible` | Unlock 页「忘记密码」链接 |
| `unlock_recovery_not_configured` | 密保找回（未配置态） |
| `unlock_recovery_answer` | 密保找回答题页（`-UITestSeedRecovery`） |
| `whatsnew_sheet` | 版本新功能 Sheet（`-UITestShowWhatsNew`） |
| `share_import_dialog` | Share 扩展导入确认（`-UITestPendingShareImports`） |
| `paywall_backup_gate` / `paywall_restore_gate` | 非 Premium 拦截（若出现） |
| `unlock` / `unlock_wrong_password` | 解锁与错误密码 |

环境变量：

| 变量 | 作用 |
|------|------|
| `L10N_SCREENSHOT_DIR` | 截图输出根目录 |
| `L10N_SCREENSHOT_LOCALES` | 子集，如 `de,ja,zh-Hans` |
| `L10N_SIM_DEST` | 模拟器，默认 `iPhone 17` |
| `L10N_RUN_VISION` | 设为 `1` 时截图后跑 Vision OCR 门禁 |

一键运行：

```bash
./IOS/scripts/run_localization_screenshots.sh
# 含 Vision OCR 校验：
./IOS/scripts/run_localization_screenshots.sh --vision
```

### CI 集成（已落地）

工作流：`.github/workflows/l10n-screenshots.yml`

- **手动触发**：Actions → L10n Screenshots → Run workflow（可填 `locales`、勾选 Vision）
- **PR 自动触发**：改动 `Localizable.xcstrings` 或 L10n 相关代码时
- **PR 门禁**：`LocalizationCoverageTests` + P0 截图 + **Vision OCR**（`L10N_RUN_VISION=1`）
- **默认语种**：`de,fr,zh-Hans,ja,en`（控制 CI 时长）
- **产物**：`l10n-screenshots-<run_id>` artifact，保留 14 天

本地等价命令：

```yaml
- name: L10n screenshot sweep (P0 locales)
  env:
    L10N_SCREENSHOT_LOCALES: de,fr,zh-Hans,ja
    L10N_SCREENSHOT_DIR: ${{ github.workspace }}/IOS/DerivedData/Regression/L10nScreenshots
  run: |
    cd IOS
    xcodebuild test \
      -project SecretSnap.xcodeproj -scheme SecretSnap \
      -destination 'platform=iOS Simulator,name=iPhone 17' \
      -only-testing:SecretSnapUITests/LocalizationScreenshotUITests/testCaptureCoreLocalizedScreenshots

- uses: actions/upload-artifact@v4
  with:
    name: l10n-screenshots
    path: IOS/DerivedData/Regression/L10nScreenshots/**/*.png
```

GitHub Actions 上执行：`./IOS/scripts/run_localization_screenshots.sh`（见仓库 workflow 文件）。

---
