#!/usr/bin/env bash
# Pre-push localization gate for Luban Lock.
#
# Runs audit_localization_gaps.py and blocks push when any locale has
# actionable gaps (iOS empty slots, master.csv pending, Android missing keys).
#
# Usage:
#   ./scripts/check_localization_on_push.sh
#   L10N_GATE_STRICT=1 ./scripts/check_localization_on_push.sh
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Support both IOS/ and iOS/ directory names.
if [[ -d "${REPO_ROOT}/IOS" ]]; then
  IOS_DIR="${REPO_ROOT}/IOS"
elif [[ -d "${REPO_ROOT}/iOS" ]]; then
  IOS_DIR="${REPO_ROOT}/iOS"
else
  echo "error: cannot find IOS/ or iOS/ under ${REPO_ROOT}" >&2
  exit 1
fi

AUDIT_SCRIPT="${IOS_DIR}/scripts/audit_localization_gaps.py"
if [[ ! -f "${AUDIT_SCRIPT}" ]]; then
  echo "error: audit script not found: ${AUDIT_SCRIPT}" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 is required but not found in PATH" >&2
  exit 1
fi

echo "Running localization gap audit..."
echo "  repo:   ${REPO_ROOT}"
echo "  script: ${AUDIT_SCRIPT}"
echo

AUDIT_ARGS=(--check)
if [[ "${L10N_GATE_STRICT:-0}" == "1" ]]; then
  AUDIT_ARGS+=(--strict)
  echo "  mode:   strict (also fails on English fallback / leftover)"
  echo
fi

cd "${IOS_DIR}"
if python3 scripts/audit_localization_gaps.py "${AUDIT_ARGS[@]}"; then
  exit 0
fi

echo
echo "Push aborted. Fix the gaps above, then retry:" >&2
echo "  ${REPO_ROOT}/scripts/check_localization_on_push.sh" >&2
exit 1
