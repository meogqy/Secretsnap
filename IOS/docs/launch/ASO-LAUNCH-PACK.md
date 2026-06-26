# SecretSnap — App Store ASO 上架文案包

> **逐语言粘贴：** [`ASO-LOCALE-INDEX.md`](./ASO-LOCALE-INDEX.md)（41 个 `{语言代码}-{中文名}.md` 文件）  
> **数据源：** [`iOS/data/aso/store-metadata.yaml`](../../data/aso/store-metadata.yaml)  
> **重新生成：**
> ```bash
> cd iOS
> python3 scripts/write_secretsnap_aso_metadata.py   # 编辑 hand-crafted 文案
> python3 scripts/generate_aso_listings.py           # 输出 docs/launch/*.md
> python3 scripts/sync_aso_catalog.py --report       # 校验字数
> ```

在 App Store Connect → **App 信息 / 版本** → 各语言本地化中，从对应 md 文件复制粘贴字段。

---

## 全局信息

| 字段 | 值 |
|------|-----|
| **App 名称** | SecretSnap |
| **Bundle ID** | `com.secretsnap.app` |
| **类别建议** | 摄影与录像 (Photo & Video) 或 工具 (Utilities) |
| **年龄分级** | 4+（含相机、订阅；按问卷结果为准） |
| **网站** | https://secretsnap.lubanlock.app |
| **隐私政策** | https://secretsnap.lubanlock.app/privacy |
| **支持 URL** | https://secretsnap.lubanlock.app/support |

**产品定位（全文统一）：** 应用内拍摄 → 本地 AES-256 加密 → 零云端；**不从系统相册批量导入**。

---

## 已翻译语言（41）

全部 41 个语言均已本地化，可直接从 [`ASO-LOCALE-INDEX.md`](./ASO-LOCALE-INDEX.md) 粘贴上架。

---

## 审核备注（Review Notes）

完整内容见 [`app-store-reviewer-notes-审核备注.md`](./app-store-reviewer-notes-审核备注.md)

---

## 隐私问卷提示

| 数据类型 | 披露 |
|----------|------|
| 照片/视频 | **否**（不访问系统相册库；仅应用内拍摄） |
| 相机 | **是** — App Functionality（拍摄 + 可选入侵抓拍） |
| 麦克风 | **是** — App Functionality（语音备忘录） |
| 购买项目 | **是** — via Apple / RevenueCat |
| 跟踪 / 关联用户 | **否** |

---

## IAP 产品 ID（与 ASC 一致）

| 类型 | Product ID |
|------|------------|
| Weekly | `com.secretsnap.app.premium.weekly` |
| Monthly | `com.secretsnap.app.premium.monthly` |
| Annual | `com.secretsnap.app.premium.annual` |
| Lifetime | `com.secretsnap.app.premium.lifetime` |

Entitlement：**Secret Snap Pro**

---

## 截图文案（5 张，英文参考）

数据源：`store-metadata.yaml` → `locales.en.screenshot_captions`

| # | Headline | Subline |
|---|----------|---------|
| 1 | Your Private Vault | Encrypted on your device. Never in the cloud. |
| 2 | Capture & Organize | Shoot photos, video & voice memos in-app |
| 3 | Break-In Alerts | Wrong password? We log it — and snap a photo. |
| 4 | Disguise Mode | Decoy password opens a harmless fake vault |
| 5 | SecretSnap Pro | 7-day free trial · Backup · Full security suite |

---

## ASC 填写顺序建议

1. **App 信息** → 名称、副标题、类别、隐私政策 URL  
2. **定价与销售范围** → 订阅组 + 4 个 IAP（已在版本页关联）  
3. **App 隐私** → 按上表填写  
4. **各语言本地化** → 从 [`ASO-LOCALE-INDEX.md`](./ASO-LOCALE-INDEX.md) 打开对应文件粘贴  
5. **版本 1.0** → 构建版本、截图（带 caption 文案）、What's New  
6. **App 审核信息** → [`app-store-reviewer-notes-审核备注.md`](./app-store-reviewer-notes-审核备注.md)
