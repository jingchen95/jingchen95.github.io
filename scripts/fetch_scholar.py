#!/usr/bin/env python3
"""Refresh the public citation total and optionally render it into the staged page."""
import argparse
import json
import os
import re
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen

AUTHOR_ID = "6qyrCt4AAAAJ"
LAST_DEPLOY = "https://jingchen95.github.io/assets/gs_data_shieldsio.json"


def read_url(url):
    with urlopen(url, timeout=25) as response:
        charset = response.headers.get_content_charset() or "utf-8"
        return response.read().decode(charset, errors="replace")


def from_serpapi(key):
    params = urlencode(dict(engine="google_scholar_author", author_id=AUTHOR_ID, api_key=key))
    data = json.loads(read_url("https://serpapi.com/search.json?" + params))
    return data["cited_by"]["table"][0]["citations"]["all"]


def from_scholar():
    page = read_url(f"https://scholar.google.com/citations?user={AUTHOR_ID}&hl=en")
    # Match the first value in the Citations row, before the recent-years total.
    match = re.search(
        r'>Citations</a>\s*</td>\s*<td class="gsc_rsb_std">([0-9,]+)</td>', page
    )
    if not match:
        raise ValueError("Missing Scholar citation total")
    return match[1].replace(",", "")


def refresh(output):
    key = os.environ.get("SERPAPI_KEY")
    sources = []
    if key:
        sources.append(("SerpApi", lambda: from_serpapi(key)))
    sources.append(("Google Scholar", from_scholar))
    sources.append(("previous deployment", lambda: json.loads(read_url(LAST_DEPLOY))["message"]))
    for label, fetch in sources:
        try:
            count = int(fetch())
            if count <= 0:
                raise ValueError("Invalid citation count")
        except Exception as error:
            # URLs in exception messages may contain the SerpApi key.
            print(f"{label} unavailable ({type(error).__name__})")
            continue
        data = {"schemaVersion": 1, "label": "citations", "message": str(count)}
        tmp = output.with_suffix(".tmp")
        tmp.write_text(json.dumps(data) + "\n")
        tmp.replace(output)
        print(f"{label}: {count} citations")
        return label != "previous deployment"
    print("Using the committed citation count")
    return False


def render(page, count):
    label = f"{count:,} citation" + ("" if count == 1 else "s")
    html, replacements = re.subn(
        r'<span id="citation-count">[^<]*</span>',
        f'<span id="citation-count">{label}</span>',
        page.read_text(encoding="utf-8"),
    )
    if replacements != 1:
        raise ValueError("Expected one citation count in the page")
    page.write_text(html, encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--html", type=Path)
    args = parser.parse_args()
    refreshed = refresh(args.output)
    if args.html:
        render(args.html, int(json.loads(args.output.read_text())["message"]))
    if not refreshed:
        raise SystemExit(1)
