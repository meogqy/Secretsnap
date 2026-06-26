# Website deployment & i18n verification

Static site root: `website/secretsnap/` → **https://secretsnap.lubanlock.app** (Caddy on `139.180.136.197`).

## One-command deploy (recommended)

```bash
cd website/secretsnap
cp .env.example .env          # set DEPLOY_HOST once
ssh-copy-id root@139.180.136.197   # one-time key setup (no passwords in scripts)
./deploy.sh
```

`deploy.sh` is **idempotent**: rebuilds `dist/`, `rsync --delete` to the server, then runs `verify_deployment.py`.

Skip post-deploy verify: `./deploy.sh --skip-verify`

## SSH security (no passwords in scripts)

**Do not** put passwords in `deploy.sh`, `.env`, or git. Use SSH public-key auth:

```bash
# 1. Generate a key (skip if you already have ~/.ssh/id_ed25519)
ssh-keygen -t ed25519 -C "lubanlock-deploy"

# 2. Copy public key to the server (enter password once interactively)
ssh-copy-id -i ~/.ssh/id_ed25519.pub root@139.180.136.197

# 3. Test passwordless login
ssh root@139.180.136.197 "echo ok"

# 4. Configure deploy target in git-ignored .env
cp .env.example .env
```

`.env` holds **host/path only** — never SSH passwords. `deploy.sh` uses `ssh -o BatchMode=yes` so it fails fast if keys are missing (no interactive password prompt).

Optional: set `SSH_IDENTITY=~/.ssh/your_deploy_key` in `.env` for a dedicated deploy key.

## Build (runs automatically in CI / Vercel / deploy.sh)

```bash
cd website/secretsnap
bash scripts/build_site.sh
```

Steps:
1. `sync_locales.py` — fill missing keys in `de.json`, `th.json`, … from `en.json`
2. `sync-locale-pages.py` — copy HTML into `/de/`, `/th/`, … for static URL prefixes

## Deployment targets

### A. Caddy + rsync (production — `139.180.136.197`)

**GitHub Actions:** `.github/workflows/website-deploy.yml`

Triggers on push to `main` when `website/secretsnap/**` changes.

**Required GitHub secrets:**

| Secret | Value |
|--------|-------|
| `WEBSITE_DEPLOY_SSH_KEY` | Private key for `root@139.180.136.197` |
| `WEBSITE_DEPLOY_HOST` | `139.180.136.197` |

**Manual deploy (without deploy.sh):**

```bash
cd website/secretsnap && bash scripts/build_site.sh
rsync -avz --delete dist/ root@139.180.136.197:/home/infrastructure/secretsnap.lubanlock.app/
python3 scripts/verify_deployment.py --base-url https://secretsnap.lubanlock.app
```

### B. Vercel (optional)

```bash
cd website/secretsnap
vercel --prod
```

`vercel.json` runs `bash scripts/build_site.sh` before publish and rewrites `/de`, `/th` routes.

### C. AWS S3 + CloudFront

```bash
bash scripts/build_site.sh
aws s3 sync . s3://YOUR_BUCKET --delete --exclude ".git/*" --exclude ".deploy/*"
aws cloudfront create-invalidation --distribution-id YOUR_ID --paths "/*"
```

## Post-deploy verification

```bash
pip install -r requirements-deploy.txt
playwright install chromium

# Full check (HTTP + rendered i18n)
python3 scripts/verify_deployment.py --base-url https://secretsnap.lubanlock.app --mode both

# Quick HTTP-only
python3 scripts/verify_deployment.py --base-url https://secretsnap.lubanlock.app --mode requests
```

**What it checks:**

| Locale | Route | Expected strings (Playwright) |
|--------|-------|------------------------------|
| `en` | `/` | `Your memories, locked on your device.`, `Home` |
| `de` | `/de/` | `Ihre Erinnerungen`, `Start`, `Warum Luban Lock` |
| `th` | `/th/` | `ความทรงจำของคุณ`, `หน้าแรก` (+ English fallback OK for untranslated legal text) |

**Fallback safety:** fails if rendered DOM contains `{{t(...)}}`, `[missing translation]`, or raw keys like `nav.home`.

Reports written to:
- `.deploy/test-report.json` — per-locale check details
- `.deploy/status.json` — deployment + last verification summary

## Cursor MCP integration

The MCP server exposes deploy status and test results directly in chat.

### 1. Install

```bash
pip install -r website/secretsnap/requirements-deploy.txt
```

### 2. Register MCP server

Copy `website/secretsnap/mcp.json.example` into your Cursor MCP config (`~/.cursor/mcp.json` or project settings). Use **absolute paths** for `cwd` and `args`.

### 3. Available tools

| Tool | Purpose |
|------|---------|
| `get_deploy_status` | Read `.deploy/status.json` (last deploy SHA, pass/fail) |
| `get_test_report` | Full `.deploy/test-report.json` with per-locale failures |
| `run_i18n_verify` | Re-run Playwright/requests against any `base_url` |

### 4. Real-time debugging in chat

After CI runs, download the `website-deploy-reports` artifact or run verify locally. Then in Cursor:

> "Use lubanlock-deploy `get_test_report` — why did `/th/` fail?"

The MCP server returns structured JSON so the agent can pinpoint:
- HTTP status errors (404 on `/th/` → `sync-locale-pages.py` not run)
- Missing localized strings (translation gap in `th.json`)
- i18n leaks (broken fallback — raw key visible to users)

**CI → MCP workflow:**
1. Push → GitHub Actions builds, deploys, verifies
2. Artifact `website-deploy-reports` contains JSON reports
3. Download artifact to `website/secretsnap/.deploy/` locally
4. MCP `get_deploy_status` / `get_test_report` reads those files in chat

Or call `run_i18n_verify(base_url="https://secretsnap.lubanlock.app")` from chat to refresh reports against production live.

## GitHub Actions manual run

```bash
gh workflow run website-deploy.yml -f base_url=https://secretsnap.lubanlock.app -f skip_deploy=false
```

Verify-only (no rsync):

```bash
gh workflow run website-deploy.yml -f skip_deploy=true
```
