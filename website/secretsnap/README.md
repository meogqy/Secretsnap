# SecretSnap website

Static marketing site for [secretsnap.lubanlock.app](https://secretsnap.lubanlock.app), with **i18next** internationalization (no bundler).

## Pages

| Path | Purpose |
|------|---------|
| `/` | Landing — hero, features overview, Pro pricing, FAQ teaser |
| `/features` | Full product description & Free vs Pro table |
| `/support` | FAQ & contact |
| `/privacy` | Privacy Policy |
| `/terms` | Terms of Service |

Localized URLs use a language prefix, e.g. `/de/`, `/de/features`, `/de/support`.

## i18n architecture

| Path | Role |
|------|------|
| `locales/en.json` | English copy (source of truth) |
| `locales/de.json` | German copy (partial; missing keys fall back to English) |
| `assets/i18n.js` | Language detection, i18next init, DOM binding |
| `scripts/sync-locale-pages.py` | Copies HTML templates into `/de/…` for static hosting |

**Libraries (CDN):** [i18next](https://www.i18next.com/) + [i18next-http-backend](https://github.com/i18next/i18next-http-backend)

### How language is chosen (priority order)

1. URL path prefix — `/de/features` → German
2. Query string — `?lang=de`
3. `localStorage` (`secretsnap.lang`)
4. Browser language (`navigator.languages`)
5. Fallback — **English** (`en`)

Missing translation keys in any locale automatically fall back to `en.json` via `fallbackLng: 'en'`.

### HTML template attributes

| Attribute | Purpose |
|-----------|---------|
| `data-i18n="key"` | Text content |
| `data-i18n-html="key"` | HTML content (supports `<1>link</1>` placeholders) |
| `data-i18n-attr="title:key;aria-label:key2"` | Element attributes |
| `data-i18n-href="/features"` | Locale-aware link (rewritten on init) |
| `data-i18n-links='[{"href":"/path"}]'` | Maps `<1>…</1>` placeholders to links |
| `data-page="home"` | Page id for `<title>` / meta description keys |

## Local preview

```bash
cd website/lubanlock
python3 -m http.server 8080
# http://localhost:8080/        → English (or browser language)
# http://localhost:8080/de/       → German
# http://localhost:8080/de/features
```

## Deploy

Full CI/CD, Vercel, verification, and **Cursor MCP** setup: **[../DEPLOY.md](../DEPLOY.md)**.

```bash
cp .env.example .env && ./deploy.sh
```

GitHub Actions (`.github/workflows/website-deploy.yml`) runs build + rsync + verify on push to `main`.

Copy the `lubanlock/` folder to the web root on your server:

```bash
rsync -avz --delete website/lubanlock/ root@139.180.136.197:/home/infrastructure/lubanlock.app/
```

Caddy serves the site from `/srv/lubanlock.app` inside the `central-caddy` container. Ensure the server serves `index.html` for directory paths (`/features`, `/de/features`, etc.).

After editing HTML templates, sync locale mirrors:

```bash
python3 scripts/sync-locale-pages.py
```

After adding keys to `locales/en.json`, backfill other locales:

```bash
python3 scripts/sync_locales.py --dry-run   # preview missing keys
python3 scripts/sync_locales.py             # fill gaps with English (keeps existing translations)
```

## Adding a new language

Example: **French (`fr`)**

### 1. Create the locale file

```bash
cp locales/en.json locales/fr.json
```

Translate strings in `fr.json`. You can ship a partial file — any missing key falls back to English.

### 2. Register the language

In `assets/i18n.js`, add `fr` to `SUPPORTED_LANGS`:

```javascript
var SUPPORTED_LANGS = ['en', 'de', 'th', 'fr'];
```

### 3. Add a switcher option

Add `<option value="fr">Français</option>` to every page’s `#lang-switcher` select (or extract nav into a shared snippet later).

### 4. Create static path mirrors

Run (auto-discovers all `locales/*.json` except `en.json`):

```bash
python3 scripts/sync-locale-pages.py
```

This creates `fr/index.html`, `fr/features/index.html`, etc. (identical templates — language comes from the URL).

### 5. Deploy

Rsync the updated `lubanlock/` folder. French pages are live at `/fr/`, `/fr/features`, …

### Tips

- Keep keys identical across all locale files; only change values.
- Use nested JSON keys (`nav.home`, `home.hero.title`) — same shape in every locale file.
- Legal pages (`privacy`, `terms`) are long; translate incrementally — English fallback is fine until complete.
- Run the local server and switch languages via the nav dropdown to verify.

## Before App Store launch

1. Add screenshots to `assets/screenshots/` (see README there).
2. Change the App Store badge from `soon` to a real link once the app is live.
3. Fill in Pro pricing amounts on the homepage if you want public pricing (optional — ASC shows live prices).

## Contact

`contact.app` — configure forwarding on your mail host.
