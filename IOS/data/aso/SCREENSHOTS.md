# App Store 截图 — HTML 渲染管线（推荐）

模拟器 XCUITest 截图容易翻页失败、画面重复。**推荐改用官网前端代码 + 品牌 CSS 生成 ASC 成片**，再按需导入 Figma 微调。

## 一键生成（12 语言 × 5 张 = 60 张）

```bash
cd iOS
pip install playwright
playwright install chromium

python3 scripts/render_aso_from_html.py --all
```

输出：`iOS/aso_screenshots/<locale>/asc/*.png`（**1290×2796**，可直接上传 App Store Connect）

## Figma 设计稿（可选）

已创建 Figma 文件：[SecretSnap ASO Screenshots](https://www.figma.com/design/1PNXK2tthUCRgftmfHgCo0)

本地预览 + 导入 Figma：

```bash
cd website/secretsnap && python3 -m http.server 8765
# 浏览器打开（可逐张 capture 进 Figma）：
# http://127.0.0.1:8765/aso/?locale=zh-Hans&slide=1
```

在 Cursor 中对 Figma MCP 说：「把 `http://127.0.0.1:8765/aso/?locale=zh-Hans&slide=1` capture 到 fileKey `1PNXK2tthUCRgftmfHgCo0`」

## 原理

| 组件 | 路径 |
|------|------|
| HTML 帧模板 | `website/secretsnap/aso/index.html` |
| 品牌 + iOS UI 样式 | `website/secretsnap/aso/asc.css` |
| 文案数据（ASO captions + app 字符串） | `website/secretsnap/aso/data/frames.json` |
| 数据导出 | `iOS/scripts/export_aso_frame_data.py` |
| Playwright 批量截图 | `iOS/scripts/render_aso_from_html.py` |

文案来源：
- **营销标题/副标题** → `iOS/data/aso/store-metadata.yaml` → `screenshot_captions`
- **App 内 UI 文案** → `iOS/data/translations/master.csv` + `website/secretsnap/locales/*.json`

## 本地预览

```bash
cd website/secretsnap
python3 -m http.server 8765
# 浏览器打开 http://localhost:8765/aso/?locale=zh-Hans&slide=1
```

`slide=1…5` 对应 5 张 ASC 截图故事线。

## 导入 Figma（可选）

Figma MCP 已连接时，可将本地页面 capture 进 Figma 继续改稿：

1. 本地起服务：`python3 -m http.server 8765`（在 `website/secretsnap`）
2. 在 Figma 创建文件后，对每张 slide 调用 `generate_figma_design`：
   - URL 示例：`http://127.0.0.1:8765/aso/?locale=zh-Hans&slide=1`
3. 在 Figma 中微调排版后，Export PNG @1x → 1290×2796 上传 ASC

> `generate_figma_design` 适合「可编辑的设计稿」；**上架直接用 `asc/` 下 PNG 即可**。

## 修改后重新生成

1. 改 ASO 文案 → 编辑 `store-metadata.yaml`
2. 改 App UI 文案 → 编辑 locale JSON / master.csv
3. 改视觉 → 编辑 `aso/asc.css` 或 `index.html`
4. 重新运行 `render_aso_from_html.py --all`

## 与旧方案对比

| 方案 | 优点 | 缺点 |
|------|------|------|
| XCUITest 模拟器 | 100% 真实 UI |  fragile、耗时长、易重复截图 |
| Pillow 合成 raw 图 | 自动化 | 依赖 raw 质量 |
| **HTML + Playwright（本方案）** | 稳定、多语言、品牌一致、可预览 | UI 为高精度 mock，非像素级真机 |

Apple 审核接受 marketing-enhanced screenshots；界面文案须与实际上架语言一致（本方案已满足）。
