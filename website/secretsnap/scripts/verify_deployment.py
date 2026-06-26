#!/usr/bin/env python3
"""Post-deploy verification for SecretSnap static website.

Checks:
  - HTTP 200 for /, /de/, /th/
  - Localized strings rendered (Playwright; requests preflight)
  - Fails on i18n leaks: {{t(...)}}, [missing translation], raw keys

Usage:
  python3 scripts/verify_deployment.py --base-url https://secretsnap.lubanlock.app
  python3 scripts/verify_deployment.py --base-url http://127.0.0.1:8878 --mode requests
  python3 scripts/verify_deployment.py --base-url https://secretsnap.lubanlock.app --mode playwright
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from verify_i18n_site import (  # noqa: E402
    REPORT_FILE,
    STATUS_FILE,
    build_report,
    build_status,
    print_summary,
    verify_playwright,
    verify_requests,
    write_json,
)


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify deployed SecretSnap website i18n")
    parser.add_argument("--base-url", default="https://secretsnap.lubanlock.app", help="Live site root URL")
    parser.add_argument(
        "--mode",
        choices=["requests", "playwright", "both"],
        default="both",
        help="requests = HTTP only; playwright = rendered DOM; both = requests then playwright",
    )
    parser.add_argument("--timeout", type=int, default=30, help="Timeout seconds")
    args = parser.parse_args()

    base_url = args.base_url.rstrip("/") + "/"
    deploy_meta = {"provider": "rsync-ssh", "method": "deploy.sh"}

    try:
        if args.mode == "requests":
            result = verify_requests(base_url, args.timeout)
            report = build_report(base_url, "requests", result)
        elif args.mode == "playwright":
            result = verify_playwright(base_url, args.timeout * 1000)
            report = build_report(base_url, "playwright", result)
        else:
            req = verify_requests(base_url, args.timeout)
            if not req["passed"]:
                report = build_report(base_url, "requests", req)
            else:
                pw = verify_playwright(base_url, args.timeout * 1000)
                report = build_report(base_url, "playwright", pw)
    except Exception as exc:
        from verify_i18n_site import utc_now

        report = {
            "schema": "lubanlock.deploy-test-report/v1",
            "generated_at": utc_now(),
            "base_url": base_url.rstrip("/"),
            "mode": args.mode,
            "passed": False,
            "error": str(exc),
            "results": {},
        }

    status = build_status(base_url, report, deploy_meta)
    write_json(REPORT_FILE, report)
    write_json(STATUS_FILE, status)

    print_summary(report)
    print(f"\nReport: {REPORT_FILE.relative_to(ROOT)}")
    return 0 if report.get("passed") else 1


if __name__ == "__main__":
    raise SystemExit(main())
