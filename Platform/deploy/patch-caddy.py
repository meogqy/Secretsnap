#!/usr/bin/env python3
"""Patch /etc/caddy/Caddyfile to add luban-platform reverse-proxy blocks.

Strategy: rewrite the ENTIRE luban.meogqy.com { ... } block each run,
keeping only the static header section. Idempotent and bulletproof
against partial-patch state.
"""
import re
import pathlib
import subprocess
import sys
import time

CADDY = pathlib.Path("/etc/caddy/Caddyfile")

# Replacement luban block. Same tls + static-cache + security-headers
# as the legacy version, but the SPA routes are simple reverse_proxies
# to the FastAPI service on :8800 (which serves /admin and /pricing
# out of its own image's web/dist).
LUBAN_BLOCK = """luban.meogqy.com {
\ttls /etc/caddy/origin-cert.pem /etc/caddy/origin-key.pem
\tencode zstd gzip
\t@static {
\t\tfile
\t\tpath /assets/* /images/* /css/* /js/* /icons/* /icons /apk/*
\t}
\theader @static {
\t\tCache-Control "public, max-age=31536000, immutable"
\t\tX-Content-Type-Options "nosniff"
\t}
\theader {
\t\tX-Frame-Options "SAMEORIGIN"
\t\tX-Content-Type-Options "nosniff"
\t\tX-XSS-Protection "1; mode=block"
\t\tX-Download-Options "noopen"
\t\tReferrer-Policy "strict-origin-when-cross-origin"
\t\tPermissions-Policy "accelerometer=(), camera=(), geolocation=(), gyroscope=(), magnetometer=(), microphone=(), payment=(), usb=()"
\t\tX-UA-Compatible "IE=edge"
\t}
\t# Legacy / short URLs
\thandle /feedback {
\t\tredir mailto:contact@luban.meogqy.com 302
\t}
\t# /apk/* is served as static + forces download
\thandle /apk/* {
\t\troot * /opt/luban-lock/site
\t\theader Content-Disposition "attachment"
\t\theader Cache-Control "no-store, no-cache, must-revalidate, max-age=0"
\t\tfile_server
\t}
\t# /api/* and SPA bundles → FastAPI service (luban-api container,
\t# network_mode: host, listening on 127.0.0.1:8800)
\thandle /api/* {
\t\treverse_proxy 127.0.0.1:8800
\t\theader Cache-Control "no-store, no-cache, must-revalidate, max-age=0"
\t}
\thandle /admin/* {
\t\treverse_proxy 127.0.0.1:8800
\t\theader Cache-Control "no-store, no-cache, must-revalidate, max-age=0"
\t}
\thandle /pricing/* {
\t\treverse_proxy 127.0.0.1:8800
\t\theader Cache-Control "no-store, no-cache, must-revalidate, max-age=0"
\t}
\t# landing + sub-pages (legacy)
\thandle {
\t\troot * /opt/luban-lock/site
\t\ttry_files {path} {path}.html /index.html
\t\tfile_server
\t}
}
"""

text = CADDY.read_text()

# Drop any existing luban.meogqy.com { ... } blocks (balanced-brace
# scan). Iterate from the end so prior offsets stay valid as we chop.
def drop_all_blocks(src, start_marker):
    out = src
    n_removed = 0
    while True:
        m = re.search(start_marker, out, flags=re.MULTILINE)
        if not m:
            break
        i = m.end()
        depth = 1
        while i < len(out) and depth:
            if out[i] == '{':
                depth += 1
            elif out[i] == '}':
                depth -= 1
            i += 1
        if i < len(out) and out[i] == '\n':
            i += 1
        out = out[:m.start()] + out[i:]
        n_removed += 1
    return out, n_removed

text, removed = drop_all_blocks(text, r"^luban\.meogqy\.com\s*\{")
print(f"Dropped {removed} existing luban.meogqy.com block(s)")

# Re-insert at end
if not text.endswith("\n"):
    text += "\n"
text += "\n# Luban Lock - Android private photo vault\n"
text += LUBAN_BLOCK
CADDY.write_text(text)
print("Wrote new luban.meogqy.com block")

r = subprocess.run(["/usr/bin/caddy", "validate", "--config", str(CADDY)],
                   capture_output=True, text=True)
if r.returncode != 0:
    print("Caddy validate FAILED:", r.stderr, file=sys.stderr)
    sys.exit(1)
print("Caddy config valid")

# Restart caddy (admin off, so we have to kill+start)
subprocess.run(["pkill", "-f", "caddy run --environ"], check=False)
time.sleep(1)
subprocess.run(["systemctl", "start", "caddy"], check=True)
time.sleep(2)
r = subprocess.run(["systemctl", "is-active", "caddy"], capture_output=True, text=True)
print("caddy status:", r.stdout.strip())
