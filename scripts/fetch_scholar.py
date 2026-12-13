#!/usr/bin/env python3
"""Write the Google Scholar citation count as badge JSON.

Usage: python scripts/fetch_scholar.py OUTPUT.json

Uses SerpApi when SERPAPI_KEY is set, otherwise reads Google Scholar directly.
Exits non-zero, leaving OUTPUT untouched, when no count can be read.
"""
import json
import os
import signal
import sys
from pathlib import Path

AUTHOR_ID = "6qyrCt4AAAAJ"


def from_serpapi(key):
    import requests

    response = requests.get(
        "https://serpapi.com/search.json",
        params={"engine": "google_scholar_author", "author_id": AUTHOR_ID, "api_key": key},
        timeout=30,
    )
    if not response.ok:  # raise_for_status() would print the URL, including the key
        raise RuntimeError(f"SerpApi returned HTTP {response.status_code}")
    return int(response.json()["cited_by"]["table"][0]["citations"]["all"])


def from_scholar():
    from scholarly import scholarly

    def on_timeout(signum, frame):
        raise TimeoutError("Google Scholar took longer than 60 seconds")

    signal.signal(signal.SIGALRM, on_timeout)
    signal.alarm(60)
    try:
        scholarly.set_timeout(10)
        scholarly.set_retries(1)
        author = scholarly.search_author_id(AUTHOR_ID)
        scholarly.fill(author, sections=["basics", "indices"])
    finally:
        signal.alarm(0)
    return int(author["citedby"])


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    output = Path(sys.argv[1])
    key = os.environ.get("SERPAPI_KEY")
    citations = from_serpapi(key) if key else from_scholar()
    if citations <= 0:
        raise ValueError(f"Implausible citation count: {citations}")
    tmp = output.with_suffix(".tmp")
    tmp.write_text(json.dumps({"schemaVersion": 1, "label": "citations", "message": str(citations)}) + "\n")
    tmp.replace(output)
    print(f"Citations: {citations}")


if __name__ == "__main__":
    main()
