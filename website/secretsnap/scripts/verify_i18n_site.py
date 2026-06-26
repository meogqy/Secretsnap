#!/usr/bin/env python3
"""Verify multilingual static site after deploy (requests + optional Playwright).

Checks:
  - HTTP 200 for /, /de/, /th/ and locale JSON files
  - Rendered page text (Playwright) contains expected localized strings
  - No i18next leak patterns (missing keys, {{t(...)}}, data-i18n empty shells)

Writes machine-readable report for CI and Cursor MCP:
  .deploy/test-report.json
  .deploy/status.json

Usage:
  python3 scripts/verify_i18n_site.py --base-url https://secretsnap.lubanlock.app
  python3 scripts/verify_i18n_site.py --base-url http://localhost:8080 --mode requests
  python3 scripts/verify_i18n_site.py --base-url https://secretsnap.lubanlock.app --mode playwright
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any
from urllib.parse import urljoin

try:
    import requests
except ImportError:
    requests = None  # type: ignore

ROOT = Path(__file__).resolve().parents[1]
DEPLOY_DIR = ROOT / ".deploy"
REPORT_FILE = DEPLOY_DIR / "test-report.json"
STATUS_FILE = DEPLOY_DIR / "status.json"
LOCALES_DIR = ROOT / "locales"

# Patterns that indicate broken i18n (must NOT appear in rendered DOM text)
LEAK_PATTERNS = [
    re.compile(r"\{\{t\([^)]+\)\}\}"),
    re.compile(r"\[missing\s+[\"']translation[\"']", re.I),
    re.compile(r"^home\.[a-zA-Z0-9_.]+$"),
    re.compile(r"^nav\.[a-zA-Z0-9_.]+$"),
]


def load_locale_routes() -> dict[str, dict[str, Any]]:
    """Build verification specs from locale JSON (home + legal pages)."""
    try:
        from locale_config import SUPPORTED_LOCALES
    except ImportError:
        SUPPORTED_LOCALES = ["en", "de", "th"]

    routes: dict[str, dict[str, Any]] = {}
    for loc in SUPPORTED_LOCALES:
        path = LOCALES_DIR / f"{loc}.json"
        if not path.exists():
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        home_title = data.get("home", {}).get("hero", {}).get("title", "")
        nav_home = data.get("nav", {}).get("home", "")
        privacy_title = data.get("privacy", {}).get("title", "")
        terms_title = data.get("terms", {}).get("title", "")
        prefix = "" if loc == "en" else f"/{loc}"
        routes[loc] = {
            "path": f"{prefix}/" if prefix else "/",
            "privacy_path": f"{prefix}/privacy" if prefix else "/privacy",
            "terms_path": f"{prefix}/terms" if prefix else "/terms",
            "locale_json": f"/locales/{loc}.json",
            "must_contain": [s for s in [home_title, nav_home, "SecretSnap"] if s],
            "privacy_must_contain": [s for s in [privacy_title, "contact.app"] if s],
            "terms_must_contain": [s for s in [terms_title, "contact.app"] if s],
            "html_lang": loc,
        }
    return routes


LOCALE_ROUTES = load_locale_routes()


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def write_json(path: Path, data: dict[str, Any]) -> None:
    DEPLOY_DIR.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def check_leaks(text: str) -> list[str]:
    issues = []
    for pattern in LEAK_PATTERNS:
        if pattern.search(text):
            issues.append(f"leak pattern: {pattern.pattern}")
    return issues


def verify_requests(base_url: str, timeout: int) -> dict[str, Any]:
    if requests is None:
        raise RuntimeError("requests not installed: pip install -r requirements-deploy.txt")

    session = requests.Session()
    session.headers["User-Agent"] = "SecretSnap-i18n-verify/1.0"
    results: dict[str, Any] = {"mode": "requests", "locales": {}, "passed": True}

    for loc, spec in LOCALE_ROUTES.items():
        entry: dict[str, Any] = {"locale": loc, "checks": [], "passed": True}
        page_url = urljoin(base_url, spec["path"])
        json_url = urljoin(base_url, spec["locale_json"])

        for label, url in [("page", page_url), ("locale_json", json_url)]:
            try:
                resp = session.get(url, timeout=timeout, allow_redirects=True)
                ok = resp.status_code == 200
                entry["checks"].append({
                    "name": f"{label}_status",
                    "url": url,
                    "status": resp.status_code,
                    "passed": ok,
                })
                if not ok:
                    entry["passed"] = False
                    results["passed"] = False
                if label == "page" and ok:
                    body = resp.text
                    leaks = check_leaks(body)
                    if leaks:
                        entry["checks"].append({
                            "name": "static_html_leaks",
                            "passed": False,
                            "details": leaks,
                        })
                        entry["passed"] = False
                        results["passed"] = False
                    # Static HTML still has placeholder text; note limitation
                    entry["checks"].append({
                        "name": "rendered_strings",
                        "passed": True,
                        "skipped": True,
                        "reason": "requests mode cannot execute client-side i18next",
                    })
                if label == "locale_json" and ok:
                    data = resp.json()
                    if not isinstance(data, dict) or "nav" not in data:
                        entry["checks"].append({
                            "name": "locale_json_shape",
                            "passed": False,
                        })
                        entry["passed"] = False
                        results["passed"] = False
            except Exception as exc:
                entry["checks"].append({
                    "name": f"{label}_error",
                    "passed": False,
                    "error": str(exc),
                })
                entry["passed"] = False
                results["passed"] = False

        results["locales"][loc] = entry

    return results


def verify_playwright(base_url: str, timeout_ms: int) -> dict[str, Any]:
    try:
        from playwright.sync_api import sync_playwright
    except ImportError as exc:
        raise RuntimeError(
            "Playwright not installed. Run: pip install -r requirements-deploy.txt && playwright install chromium"
        ) from exc

    results: dict[str, Any] = {"mode": "playwright", "locales": {}, "passed": True}

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        page = browser.new_page()

        for loc, spec in LOCALE_ROUTES.items():
            entry: dict[str, Any] = {"locale": loc, "checks": [], "passed": True}
            url = urljoin(base_url, spec["path"])

            try:
                resp = page.goto(url, wait_until="networkidle", timeout=timeout_ms)
                status = resp.status if resp else 0
                status_ok = status == 200
                entry["checks"].append({
                    "name": "page_status",
                    "url": url,
                    "status": status,
                    "passed": status_ok,
                })
                if not status_ok:
                    entry["passed"] = False
                    results["passed"] = False

                page.wait_for_selector("body.i18n-ready", timeout=timeout_ms)
                html_lang = page.locator("html").get_attribute("lang") or ""
                lang_ok = html_lang == spec["html_lang"]
                entry["checks"].append({
                    "name": "html_lang",
                    "expected": spec["html_lang"],
                    "actual": html_lang,
                    "passed": lang_ok,
                })
                if not lang_ok:
                    entry["passed"] = False
                    results["passed"] = False

                body_text = page.locator("body").inner_text()
                leaks = check_leaks(body_text)
                if leaks:
                    entry["checks"].append({
                        "name": "rendered_leaks",
                        "passed": False,
                        "details": leaks,
                    })
                    entry["passed"] = False
                    results["passed"] = False
                else:
                    entry["checks"].append({"name": "rendered_leaks", "passed": True})

                missing_strings = [
                    s for s in spec["must_contain"] if s not in body_text
                ]
                strings_ok = not missing_strings
                entry["checks"].append({
                    "name": "localized_strings",
                    "expected": spec["must_contain"],
                    "missing": missing_strings,
                    "passed": strings_ok,
                })
                if not strings_ok:
                    entry["passed"] = False
                    results["passed"] = False

                for legal_name, legal_path_key in [
                    ("privacy", "privacy_path"),
                    ("terms", "terms_path"),
                ]:
                    legal_must = spec.get(f"{legal_name}_must_contain", [])
                    if not legal_must:
                        continue
                    legal_url = urljoin(base_url, spec[legal_path_key])
                    try:
                        page.goto(legal_url, wait_until="networkidle", timeout=timeout_ms)
                        page.wait_for_selector("body.i18n-ready", timeout=timeout_ms)
                        legal_text = page.locator("body").inner_text()
                        legal_missing = [s for s in legal_must if s not in legal_text]
                        legal_ok = not legal_missing
                        entry["checks"].append({
                            "name": f"{legal_name}_localized",
                            "url": legal_url,
                            "expected": legal_must,
                            "missing": legal_missing,
                            "passed": legal_ok,
                        })
                        if not legal_ok:
                            entry["passed"] = False
                            results["passed"] = False
                    except Exception as legal_exc:
                        entry["checks"].append({
                            "name": f"{legal_name}_error",
                            "passed": False,
                            "error": str(legal_exc),
                        })
                        entry["passed"] = False
                        results["passed"] = False

            except Exception as exc:
                entry["checks"].append({
                    "name": "playwright_error",
                    "passed": False,
                    "error": str(exc),
                })
                entry["passed"] = False
                results["passed"] = False

            results["locales"][loc] = entry

        browser.close()

    return results


def build_report(base_url: str, mode: str, verify_result: dict[str, Any]) -> dict[str, Any]:
    return {
        "schema": "lubanlock.deploy-test-report/v1",
        "generated_at": utc_now(),
        "base_url": base_url.rstrip("/"),
        "mode": mode,
        "passed": verify_result.get("passed", False),
        "summary": {
            "locales_tested": list(LOCALE_ROUTES.keys()),
            "locales_passed": [
                loc for loc, data in verify_result.get("locales", {}).items()
                if data.get("passed")
            ],
        },
        "results": verify_result,
    }


def build_status(base_url: str, report: dict[str, Any], deploy_meta: dict[str, Any]) -> dict[str, Any]:
    return {
        "schema": "lubanlock.deploy-status/v1",
        "updated_at": utc_now(),
        "site_url": base_url.rstrip("/"),
        "deployment": deploy_meta,
        "verification": {
            "passed": report["passed"],
            "mode": report["mode"],
            "last_run": report["generated_at"],
            "report_path": str(REPORT_FILE.relative_to(ROOT)),
        },
    }


def print_summary(report: dict[str, Any]) -> None:
    print(f"Base URL: {report['base_url']}")
    print(f"Mode:     {report['mode']}")
    print(f"Passed:   {report['passed']}")
    for loc, data in report["results"].get("locales", {}).items():
        flag = "OK" if data.get("passed") else "FAIL"
        print(f"  [{flag}] {loc}")
        for check in data.get("checks", []):
            if not check.get("passed") and not check.get("skipped"):
                print(f"       - {check.get('name')}: {check}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify SecretSnap website i18n")
    parser.add_argument("--base-url", default="https://secretsnap.lubanlock.app", help="Deployed site root URL")
    parser.add_argument(
        "--mode",
        choices=["requests", "playwright", "both"],
        default="both",
        help="Verification mode (both = playwright with requests preflight)",
    )
    parser.add_argument("--timeout", type=int, default=30, help="HTTP timeout seconds")
    parser.add_argument("--deploy-sha", default="", help="Git commit SHA for status.json")
    parser.add_argument("--deploy-ref", default="", help="Git ref for status.json")
    args = parser.parse_args()

    base_url = args.base_url.rstrip("/") + "/"
    deploy_meta = {
        "provider": "caddy-rsync",
        "host": "139.180.136.197",
        "git_sha": args.deploy_sha or None,
        "git_ref": args.deploy_ref or None,
    }

    try:
        if args.mode in ("requests", "both"):
            req_result = verify_requests(base_url, args.timeout)
            if args.mode == "requests":
                report = build_report(base_url, "requests", req_result)
            elif not req_result["passed"]:
                report = build_report(base_url, "requests", req_result)
            else:
                pw_result = verify_playwright(base_url, args.timeout * 1000)
                report = build_report(base_url, "playwright", pw_result)
        else:
            pw_result = verify_playwright(base_url, args.timeout * 1000)
            report = build_report(base_url, "playwright", pw_result)
    except Exception as exc:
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
    print(f"\nWrote {REPORT_FILE.relative_to(ROOT)}")
    print(f"Wrote {STATUS_FILE.relative_to(ROOT)}")
    return 0 if report.get("passed") else 1


if __name__ == "__main__":
    raise SystemExit(main())
