# Luban Platform

鲁班锁 (Luban Lock) 的云端后端 — 卡密激活、会员状态校验、推送、计费。

## 目录

```
Platform/
├── luban_api/                 # FastAPI 源码
│   ├── main.py                #   入口
│   ├── config.py              #   配置 (env 读取)
│   ├── db.py                  #   SQLAlchemy 2 async + asyncpg
│   ├── deps.py                #   依赖注入
│   ├── security.py            #   HTTP Basic + 签名
│   ├── models/                #   ORM 模型
│   ├── schemas/               #   Pydantic
│   ├── routers/               #   路由
│   │   ├── plans.py           #   GET  /api/plans
│   │   ├── activate.py        #   POST /api/activate
│   │   ├── heartbeat.py       #   POST /api/heartbeat
│   │   └── admin.py           #   /admin/*  (BasicAuth)
│   ├── services/              #   业务逻辑
│   │   ├── code_gen.py        #   卡密生成 + HMAC
│   │   ├── signature.py       #   激活响应签名 (防客户端伪造)
│   │   └── codes_repo.py      #   高级查询
│   └── web/                   #   admin 简单后台
│       ├── routes.py
│       └── templates/
├── alembic/                   # DB 迁移
│   ├── env.py
│   └── versions/
├── scripts/                   # 运维脚本
│   ├── gen_codes.py           # 命令行批量生成卡密
│   └── init_db.sh             # 初始化 PG
├── tests/                     # 单元/集成测试
├── pyproject.toml             # uv / poetry 依赖
├── .env.example               # 环境变量样例
├── .gitignore
├── Dockerfile                 # 容器化 (可选, 方便本地试)
├── docker-compose.yml         # 本地一键起 PG + API
└── README.md                  # 本文件
```

## 技术栈

| 组件 | 选型 | 版本 |
|---|---|---|
| API 框架 | FastAPI | 0.115+ |
| ASGI 进程 | uvicorn | 0.32+ |
| ORM | SQLAlchemy 2 (async) | 2.0+ |
| DB 驱动 | asyncpg | 0.30+ |
| DB | PostgreSQL | 16+ |
| 迁移 | alembic | 1.13+ |
| 模板 | Jinja2 | 3.1+ |
| 包管理 | uv | 0.5+ |
| Python | 3.11+ | |

## 本地开发

```bash
# 1. 装 uv (一次性)
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. 装依赖
cd Platform
uv sync

# 3. 启动 PG (用 docker compose)
docker compose up -d postgres

# 4. 跑迁移
uv run alembic upgrade head

# 5. 启 API
uv run uvicorn luban_api.main:app --reload --port 8800

# 6. 看 Swagger UI
open http://localhost:8800/docs
```

## 端到端测试

```bash
# 生成 1 张终身激活码
uv run python -m scripts.gen_codes --tier LIFETIME --count 1

# 用 curl 激活 (假设码是 LL-LIF-XXXX-XXXX)
curl -X POST http://localhost:8800/api/activate \
    -H "Content-Type: application/json" \
    -d '{"code":"LL-LIF-XXXX-XXXX","device_id":"test-device-1"}'

# heartbeat 校验
curl -X POST http://localhost:8800/api/heartbeat \
    -H "Content-Type: application/json" \
    -d '{"device_id":"test-device-1","tier":"LIFETIME","expires_at":null,"signature":"..."}'
```

## 部署

代码本地开发完成后, 通过 rsync 同步到云端服务器 `/opt/luban-api/`, 由 systemd 拉起 uvicorn。

云端域名 `luban.meogqy.com` 在 caddy 中反代 `/api/*` 和 `/admin/*` 到 `localhost:8800`。

## API 端点一览

| 方法 | 路径 | 鉴权 | 用途 |
|---|---|---|---|
| GET  | `/api/plans`                | 公开 | 获取套餐定义 |
| POST | `/api/activate`             | 公开 | 卡密激活 |
| POST | `/api/heartbeat`            | 公开 | 校验会员仍有效 |
| GET  | `/admin/`                   | BasicAuth | 后台首页 |
| POST | `/admin/codes/generate`     | BasicAuth | 批量生成卡密 |
| GET  | `/admin/codes`              | BasicAuth | 查询卡密列表 |
| POST | `/admin/codes/{hash}/revoke`| BasicAuth | 吊销 |
| GET  | `/admin/activations`        | BasicAuth | 激活记录 |

## 卡密格式

```
LL-MON-XXXXXXXX    月度 (9.9)    e.g. LL-MON-7K3F9P2N
LL-YEA-XXXXXXXX    年度 (99)     e.g. LL-YEA-A8D2B6X1
LL-LIF-XXXXXXXX    终身 (199)    e.g. LL-LIF-Q5M3V7C9
```

16 位 Base32 (去歧义 0/O/1/I/L), 前缀一眼看出套餐。

## 安全模型

- **卡密 hash 存储**：DB 只存 SHA-256, 明文不落库
- **激活响应签名**：服务端用 HMAC 签名 tier+expires_at+device_id, 客户端缓存在本地, 离线时也能验签
- **设备绑定 (可选)**：每码限 1 设备, 防止薅羊毛
- **限流**：同 IP 激活 5 次/小时
- **admin BasicAuth**：用户名/密码在 .env, 支持 TOTP 升级
