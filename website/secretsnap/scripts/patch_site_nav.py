#!/usr/bin/env python3
"""Apply shared site-nav partial to master HTML pages and bump asset cache keys."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PARTIAL = ROOT / "partials" / "site-nav.html"
PAGES = [
    ROOT / "index.html",
    ROOT / "features" / "index.html",
    ROOT / "support" / "index.html",
    ROOT / "privacy" / "index.html",
    ROOT / "terms" / "index.html",
]

NAV_RE = re.compile(
    r"  <nav class=\"site-nav\".*?</nav>\n",
    re.DOTALL,
)


def main() -> None:
    nav_html = PARTIAL.read_text(encoding="utf-8")
    if not nav_html.endswith("\n"):
        nav_html += "\n"

    for page in PAGES:
        text = page.read_text(encoding="utf-8")
        if not NAV_RE.search(text):
            raise SystemExit(f"No site-nav block found in {page}")
        text = NAV_RE.sub(nav_html, text, count=1)
        text = text.replace("/assets/site.css?v=5", "/assets/site.css?v=6")
        text = text.replace("/assets/site.css?v=6", "/assets/site.css?v=7")
        text = text.replace("/assets/i18n.js?v=2", "/assets/i18n.js?v=3")
        text = text.replace("/assets/i18n.js?v=3", "/assets/i18n.js?v=4")
        text = text.replace("/assets/i18n.js?v=4", "/assets/i18n.js?v=7")
        page.write_text(text, encoding="utf-8")
        print(f"Patched {page.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
