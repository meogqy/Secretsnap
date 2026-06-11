#!/usr/bin/env bash
# Helper to make scripts executable locally. (chmod via a real shell
# wasn't always available during the build session, so we wrap it
# in this script that the user can run.)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
chmod +x "$HERE/init_db.sh" \
         "$HERE/../scripts/init_db.sh" \
         "$HERE/install.sh" \
         "$HERE/sync.sh" 2>/dev/null || true
echo "Done."
