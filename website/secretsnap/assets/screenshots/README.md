# Website screenshots

## Web assets (deployed)

Compressed JPEGs used on the homepage showcase (`index.html`):

| File | Screen |
|------|--------|
| `web-01-onboarding-privacy.jpg` | Onboarding — offline privacy |
| `web-02-intrusion-capture.jpg` | Onboarding — intruder capture |
| `web-03-decoy-vault.jpg` | Onboarding — disguise / decoy vault |
| `web-04-paywall.jpg` | SecretSnap Pro paywall |

## Full-resolution PNGs

`01-*.png` … `05-*.png` are raw simulator captures (for App Store reuse). Not linked directly on the site.

## Regenerate

From repo root:

```bash
chmod +x ios_en/scripts/capture_website_screenshots.sh
./ios_en/scripts/capture_website_screenshots.sh
rsync -avz website/lubanlock/ root@139.180.136.197:/home/infrastructure/lubanlock.app/
```

Bump `?v=` on `/assets/site.css` in HTML after CSS changes.
