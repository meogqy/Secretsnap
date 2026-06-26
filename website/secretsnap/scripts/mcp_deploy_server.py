#!/usr/bin/env python3
"""Cursor MCP server — SecretSnap website deployment status & i18n verification.

Exposes tools to read CI/deploy reports and re-run verification from chat.

Setup (add to ~/.cursor/mcp.json or project MCP config):
  {
    "mcpServers": {
      "lubanlock-deploy": {
        "command": "python3",
        "args": ["/absolute/path/to/website/lubanlock/scripts/mcp_deploy_server.py"],
        "cwd": "/absolute/path/to/website/lubanlock"
      }
    }
  }

Tools:
  - get_deploy_status   → .deploy/status.json
  - get_test_report     → .deploy/test-report.json
  - run_i18n_verify     → runs verify_i18n_site.py against a base URL
"""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEPLOY_DIR = ROOT / ".deploy"
STATUS_FILE = DEPLOY_DIR / "status.json"
REPORT_FILE = DEPLOY_DIR / "test-report.json"
VERIFY_SCRIPT = ROOT / "scripts" / "verify_i18n_site.py"

try:
    from mcp.server.fastmcp import FastMCP
except ImportError:
    print("Install MCP SDK: pip install -r requirements-deploy.txt", file=sys.stderr)
    raise

mcp = FastMCP("lubanlock-deploy")


def _read_json(path: Path) -> dict:
    if not path.exists():
        return {
            "error": f"File not found: {path}",
            "hint": "Run deploy workflow or: python3 scripts/verify_i18n_site.py --base-url https://secretsnap.lubanlock.app",
        }
    return json.loads(path.read_text(encoding="utf-8"))


@mcp.tool()
def get_deploy_status() -> str:
    """Return latest deployment + verification summary from .deploy/status.json."""
    return json.dumps(_read_json(STATUS_FILE), ensure_ascii=False, indent=2)


@mcp.tool()
def get_test_report() -> str:
    """Return full multilingual test report from .deploy/test-report.json."""
    return json.dumps(_read_json(REPORT_FILE), ensure_ascii=False, indent=2)


@mcp.tool()
def run_i18n_verify(base_url: str = "https://secretsnap.lubanlock.app", mode: str = "playwright") -> str:
    """Run i18n verification against a deployed site and refresh MCP report files.

    Args:
        base_url: Site root, e.g. https://secretsnap.lubanlock.app or http://localhost:8080
        mode: requests | playwright | both
    """
    if not VERIFY_SCRIPT.exists():
        return json.dumps({"error": f"Missing script: {VERIFY_SCRIPT}"})

    cmd = [
        sys.executable,
        str(VERIFY_SCRIPT),
        "--base-url",
        base_url,
        "--mode",
        mode,
    ]
    proc = subprocess.run(
        cmd,
        cwd=ROOT,
        capture_output=True,
        text=True,
        timeout=180,
    )
    payload = {
        "exit_code": proc.returncode,
        "stdout": proc.stdout,
        "stderr": proc.stderr,
        "status": _read_json(STATUS_FILE),
        "report": _read_json(REPORT_FILE),
    }
    return json.dumps(payload, ensure_ascii=False, indent=2)


if __name__ == "__main__":
    mcp.run()
