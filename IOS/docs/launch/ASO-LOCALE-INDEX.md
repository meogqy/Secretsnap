# App Store ASO Listing — Locale Index

Copy/paste fields from each file into **App Store Connect → iOS App → [Version] → [Locale]**.

**Quick paste UI:** open [`aso-paste.html`](./aso-paste.html) in a browser (one-click copy per field, ASC locale order).

**Filename format:** `{语言代码}-{中文名}.md`（例如 `ja-日语.md`）

Screenshots / App Preview: handled in **ASO-Factory** (not in these files).

Shared (all locales):

- Reviewer notes & privacy hints → [`app-store-reviewer-notes-审核备注.md`](./app-store-reviewer-notes-审核备注.md)
- Marketing URL → `https://secretsnap.lubanlock.app/`
- Support URL → `https://secretsnap.lubanlock.app/support`

**Canonical source:** [`iOS/data/aso/store-metadata.yaml`](../data/aso/store-metadata.yaml)

Regenerate:

```bash
cd iOS && python3 scripts/generate_aso_listings.py
```

Edit copy in `scripts/write_secretsnap_aso_metadata.py` or `data/aso/store-metadata.yaml`, then re-run.

---

## Locale → file mapping

| 中文 | App Store Connect locale | File |
|------|--------------------------|------|
| 英语美国 **主要** | English (U.S.) — Primary | [`en-US-英语美国.md`](./en-US-英语美国.md) |
| 简体中文 | Chinese (Simplified) | [`zh-Hans-简体中文.md`](./zh-Hans-简体中文.md) |
| 繁体中文 | Chinese (Traditional) | [`zh-Hant-繁体中文.md`](./zh-Hant-繁体中文.md) |
| 日语 | Japanese | [`ja-日语.md`](./ja-日语.md) |
| 韩语 | Korean | [`ko-韩语.md`](./ko-韩语.md) |
| 德语 | German | [`de-德语.md`](./de-德语.md) |
| 法语 | French | [`fr-法语.md`](./fr-法语.md) |
| 西班牙语 | Spanish | [`es-西班牙语.md`](./es-西班牙语.md) |
| 葡萄牙语巴西 | Portuguese (Brazil) | [`pt-葡萄牙语巴西.md`](./pt-葡萄牙语巴西.md) |
| 意大利语 | Italian | [`it-意大利语.md`](./it-意大利语.md) |
| 俄语 | Russian | [`ru-俄语.md`](./ru-俄语.md) |
| 越南语 | Vietnamese | [`vi-越南语.md`](./vi-越南语.md) |
| 泰语 | Thai | [`th-泰语.md`](./th-泰语.md) |
| 北印度语 | Hindi | [`hi-北印度语.md`](./hi-北印度语.md) |
| 孟加拉语 | Bengali | [`bn-孟加拉语.md`](./bn-孟加拉语.md) |
| 旁遮普语 | Punjabi | [`pa-旁遮普语.md`](./pa-旁遮普语.md) |
| 马拉地语 | Marathi | [`mr-马拉地语.md`](./mr-马拉地语.md) |
| 马拉雅拉姆语 | Malayalam | [`ml-马拉雅拉姆语.md`](./ml-马拉雅拉姆语.md) |
| 泰米尔语 | Tamil | [`ta-泰米尔语.md`](./ta-泰米尔语.md) |
| 泰卢固语 | Telugu | [`te-泰卢固语.md`](./te-泰卢固语.md) |
| 坎纳达语 | Kannada | [`kn-坎纳达语.md`](./kn-坎纳达语.md) |
| 古吉拉特语 | Gujarati | [`gu-古吉拉特语.md`](./gu-古吉拉特语.md) |
| 奥里亚语 | Odia | [`or-奥里亚语.md`](./or-奥里亚语.md) |
| 波兰语 | Polish | [`pl-波兰语.md`](./pl-波兰语.md) |
| 荷兰语 | Dutch | [`nl-荷兰语.md`](./nl-荷兰语.md) |
| 捷克语 | Czech | [`cs-捷克语.md`](./cs-捷克语.md) |
| 克罗地亚语 | Croatian | [`hr-克罗地亚语.md`](./hr-克罗地亚语.md) |
| 罗马尼亚语 | Romanian | [`ro-罗马尼亚语.md`](./ro-罗马尼亚语.md) |
| 瑞典语 | Swedish | [`sv-瑞典语.md`](./sv-瑞典语.md) |
| 斯洛伐克语 | Slovak | [`sk-斯洛伐克语.md`](./sk-斯洛伐克语.md) |
| 斯洛文尼亚语 | Slovenian | [`sl-斯洛文尼亚语.md`](./sl-斯洛文尼亚语.md) |
| 乌克兰语 | Ukrainian | [`uk-乌克兰语.md`](./uk-乌克兰语.md) |
| 希腊语 | Greek | [`el-希腊语.md`](./el-希腊语.md) |
| 匈牙利语 | Hungarian | [`hu-匈牙利语.md`](./hu-匈牙利语.md) |
| 丹麦语 | Danish | [`da-丹麦语.md`](./da-丹麦语.md) |
| 芬兰语 | Finnish | [`fi-芬兰语.md`](./fi-芬兰语.md) |
| 挪威语 | Norwegian | [`nb-挪威语.md`](./nb-挪威语.md) |
| 加泰罗尼亚语 | Catalan | [`ca-加泰罗尼亚语.md`](./ca-加泰罗尼亚语.md) |
| 土耳其语 | Turkish | [`tr-土耳其语.md`](./tr-土耳其语.md) |
| 马来语 | Malay | [`ms-马来语.md`](./ms-马来语.md) |
| 印度尼西亚语 | Indonesian | [`id-印度尼西亚语.md`](./id-印度尼西亚语.md) |

---

## Fields in each locale file

| Section | ASC field | Limit |
|---------|-----------|-------|
| App Name | Name | 30 chars (brand) |
| Subtitle | Subtitle | 30 chars |
| Promotional Text | Promotional Text | 170 chars |
| Description | Description | 4000 chars |
| Keywords | Keywords | 100 chars, commas, no spaces after commas |
| What's New | What's New in This Version | 4000 chars |
