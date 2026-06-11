# Luban Web — Vue 3 + Vite + TS

鲁班锁 (Luban Lock) 平台前端:
- 公开页 `/pricing` — 套餐购买页 (微信收款码,移动端优先)
- 管理后台 `/admin` — 卡密生成 / 列表 / 吊销 / 统计图表 (Element Plus)
- 后续: 用户中心 / IM 客服 / 数据可视化

## 技术栈

- Vue 3 (Composition API, `<script setup>`)
- Vite 6
- TypeScript 5
- Vue Router 4 + Pinia
- Element Plus 2.9 (深色主题定制)
- ECharts 5 + vue-echarts (Dashboard 图表)
- ofetch (HTTP)
- SCSS (深色品牌色与 luban.meogqy.com 一致)
- Vitest (测试)

## 开发

```bash
# 装依赖 (用 pnpm)
pnpm install

# 同时需要启后端 (因为 vite proxy /api 到 8800)
cd .. && uv run uvicorn luban_api.main:app --port 8800 --reload

# 启前端
pnpm dev
# 打开 http://localhost:5173
```

## 构建

```bash
pnpm build
# 产物在 dist/ — 整个目录直接给 caddy serve
```

## 部署

`dist/` 上传到服务器 `/opt/luban-api/web/dist`, caddy 在 luban.meogqy.com
块里加:

```caddyfile
handle /admin/assets/* {
    root * /opt/luban-api/web/dist
    header Cache-Control "public, max-age=31536000, immutable"
    file_server
}
handle /admin {
    root * /opt/luban-api/web/dist
    rewrite * /index.html
    file_server
}
handle /pricing {
    root * /opt/luban-api/web/dist
    rewrite * /index.html
    file_server
}
```

## 目录

```
web/
├── public/favicon.svg
├── src/
│   ├── main.ts
│   ├── App.vue
│   ├── env.d.ts
│   ├── api/                # ofetch client + endpoints + TS types
│   ├── stores/             # Pinia (auth, plans)
│   ├── router/             # Vue Router
│   ├── styles/             # SCSS variables + global + element overrides
│   ├── utils/              # clipboard, format
│   ├── views/
│   │   ├── pricing/        # 公开
│   │   └── admin/          # 后台 (Layout + 4 pages)
│   └── components/         # (后续) 共享组件
└── tests/                  # Vitest
```

## 后续规划

- [ ] **i18n** (zh-CN / en) — 当前默认中文
- [ ] **用户中心** — 设备迁移 / 续费 / 发票
- [ ] **IM 客服** — WebSocket + vue-echarts 双工
- [ ] **数据可视化** — 销售漏斗 / LTV / 留存
- [ ] **PWA** — 离线访问 + 添加到桌面
- [ ] **SSR** — Nuxt 3 (SEO 友好)
