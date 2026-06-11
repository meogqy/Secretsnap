# 变更日志

## 0.1.0 (2026-06-11) - 初版

### 公开 API
- `GET /api/plans` - 套餐目录 (FREE / MONTHLY / YEARLY / LIFETIME)
- `POST /api/activate` - 卡密激活
- `POST /api/heartbeat` - 会员状态二次验证

### Admin 后台 (HTTP Basic Auth)
- `GET /admin/` - 仪表盘 (统计 + 最近 20 条)
- `GET /admin/codes` - 卡密列表 (支持按套餐/批次/状态筛选)
- `POST /admin/codes/generate` - 表单生成
- `POST /admin/codes/{hash}/revoke` - 吊销
- `POST /api/admin/codes/generate` - JSON 生成 (供脚本)
- `GET /api/admin/codes` - JSON 列表
- `POST /api/admin/codes/{hash}/revoke` - JSON 吊销
- `GET /api/admin/stats` - 统计

### 数据模型
- `activation_codes` - 卡密库存 (hash, tier, batch, issued/consumed/revoked)
- `activations` - 设备绑定 (device_id, tier, expires_at)

### 安全
- 卡密 SHA-256 存储, 不落明文
- 激活响应 HMAC 签名, 客户端离线可校验
- 单码单设备绑定 (可关)
- 同 IP 激活 5 次/小时限流
- 24h heartbeat 宽限期

### 部署
- FastAPI 0.115 + SQLAlchemy 2.0 async + asyncpg
- PostgreSQL 16 (alembic 迁移)
- systemd 单元 (2 worker, 127.0.0.1:8800)
- Caddy 反代 /api/* 和 /admin/*
- Docker Compose 本地一键起
