# Secretsnap — DEVELOPMENT_LOG

**Purpose**: 任务锚点文件。与 LubanLock 同构的 l10n / 发布配置待办追踪。

**Hub 对齐**: `/Users/qigangye/projects/ai_translate`

---

## 0. 总览

| 优先级 | Pending | In-Progress | Completed | Cancelled |
|---|---|---|---|---|
| 🔴 P0 l10n / 发布 | 3 | 0 | 2 | 0 |
| 🟡 P1 配置 / 文档 | 4 | 0 | 0 | 0 |
| 🟢 P2 产品 | 1 | 0 | 0 | 0 |

---

## 1. 详细任务表

### 1.1 🔴 P0

| ID | 任务 | Status | Confidence | Source | Files |
|---|---|---|---|---|---|
| P0-C01 | **`LOCALIZATIONS` 41 语言** | Completed | 100 | l10n 审计 | `iOS/project.yml:25` |
| P0-C02 | **`Localizable.xcstrings` 41 语言** | Completed | 100 | l10n 审计 | `iOS/SecretSnap/Resources/Localizable.xcstrings` |
| **P0-01** | **删除 `Info.plist` 重复 `CFBundleLocalizations`** | Pending | 100 | l10n 审计 | `iOS/SecretSnap/Resources/Info.plist:15-54` |
| **P0-02** | **主 Target `GENERATE_INFOPLIST_FILE: NO`** | Pending | 100 | 架构防御 | `iOS/project.yml:35-44` |
| **P0-03** | **极简 Info.plist：移除 `CFBundleLocalizations`** | Pending | 95 | 极简 plist | 同上 |

### 1.2 🟡 P1

| ID | 任务 | Status | Confidence | Source | Files |
|---|---|---|---|---|---|
| **P1-01** | **hub `sync_languages.py` 同步 `iOS/languages.yml`** | Pending | 100 | hub 工作流 | `iOS/languages.yml` (缺失) |
| **P1-02** | **`xcodegen generate` + 41 `.lproj` 验证** | Pending | 95 | l10n 治理 | `iOS/SecretSnap.xcodeproj` |
| **P1-03** | **`iOS/docs/l10n_standards.md` 副本** | Pending | 85 | 文档统一 | 新建 |
| **P1-04** | **CI `check_l10n --project Secretsnap --strict`** | Pending | 90 | hub CI | `.github/workflows/*` |
| **P1-05** | **RevenueCat 预构建脚本与 l10n PR 无冲突验证** | Pending | 80 | `project.yml:48-57` | `iOS/project.yml` |

### 1.3 🟢 P2

| ID | 任务 | Status | Confidence | Source | Files |
|---|---|---|---|---|---|
| **P2-01** | **iCloud / 本地传输文案与 41 语言缺口扫描** | Pending | 75 | 产品特性 | `iOS/SecretSnap/**/*.swift` |

---

## 2. 审计证据

与 LubanLock 相同模式：`Info.plist` 第 15–54 行每语言重复 3 次；主 target 无 `GENERATE_INFOPLIST_FILE: NO`；无 `iOS/languages.yml`。

```bash
plutil -remove CFBundleLocalizations iOS/SecretSnap/Resources/Info.plist
```

---

## 3. 更新日志

- **2026-06-20**: 初版。合并 l10n 审计与 hub 对齐待办。
