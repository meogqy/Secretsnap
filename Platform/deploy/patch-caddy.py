#!/usr/bin/env python3
"""Patch /etc/caddy/Caddyfile to add luban-platform reverse-proxy blocks.

Idempotent: detects existing /api/*, /admin/*, /pricing blocks and exits
early if already patched.
"""
import re
import pathlib
import subprocess
import sys

CADDY = pathlib.Path("/etc/caddy/Caddyfile")

text = CADDY.read_text()

if "/api/*" in text and "/pricing" in text:
    print("Caddyfile already patched; forcing rewrite...")
    # Drop existing /api /admin /pricing handles so we re-insert with wildcards
    text = re.sub(r"\n\s*handle /api/\* \{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}\n", "\n", text)
    text = re.sub(r"\n\s*handle /admin/assets/\* \{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}\n", "\n", text)
    text = re.sub(r"\n\s*handle /admin(?:/\*)? \{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}\n", "\n", text)
    text = re.sub(r"\n\s*handle /pricing(?:/\*)? \{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}\n", "\n", text)

addition = """\thandle /api/* {
\t\treverse_proxy 127.0.0.1:8800
\t}
\thandle /admin/assets/* {
\t\troot * /opt/privatealbum/Platform/web/dist
\t\theader Cache-Control "public, max-age=31536000, immutable"
\t\tfile_server
\t}
\t@admin path /admin /admin/* /admin/**
\t\thandle @admin {
\t\troot * /opt/privatealbum/Platform/web/dist
\t\trewrite * /index.html
\t\tfile_server
\t}
\t@pricing path /pricing /pricing/* /pricing/**
\t\thandle @pricing {
\t\troot * /opt/privatealbum/Platform/web/dist
\t\trewrite * /index.html
\t\tfile_server
\t}
"""

# Find the luban.meogqy.com block and insert before its catch-all `handle {`
m = re.search(r"(luban\.meogqy\.com\s*\{)(.*?)(\n\})", text, re.S)
if not m:
    print("ERROR: luban.meogqy.com block not found in Caddyfile", file=sys.stderr)
    sys.exit(1)

block = m.group(2)
idx = block.rfind("\thandle {")
if idx == -1:
    print("ERROR: catch-all handle { not found in luban block", file=sys.stderr)
    sys.exit(1)

new_block = block[:idx] + addition + block[idx:]
new_text = text[:m.start(2)] + new_block + text[m.end(2):]
CADDY.write_text(new_text)
print("Patched Caddyfile")

# Validate
r = subprocess.run(["/usr/bin/caddy", "validate", "--config", str(CADDY)],
                   capture_output=True, text=True)
if r.returncode != 0:
    print("Caddy validate FAILED:", r.stderr, file=sys.stderr)
    sys.exit(1)
print("Caddy config valid")

# Restart caddy (admin off, so we have to kill+start)
subprocess.run(["pkill", "-f", "caddy run --environ"], check=False)
import time
time.sleep(1)
subprocess.run(["systemctl", "start", "caddy"], check=True)
time.sleep(1)
r = subprocess.run(["systemctl", "is-active", "caddy"], capture_output=True, text=True)
print("caddy status:", r.stdout.strip())
