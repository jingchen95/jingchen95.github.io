#!/usr/bin/env bash
# Copy the public site files into a build folder and stamp the last-updated date.
# Usage: scripts/stage_site.sh [FOLDER]   (default: _build)
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:-_build}

rm -rf "$out"
mkdir -p "$out"
# Only what is listed here is published.
cp index.html stylesheet.css site.webmanifest favicon* apple-touch-icon* icon-* "$out"/
cp -R assets images files "$out"/
find "$out" -name .DS_Store -delete

# The date of the latest commit, so a weekly citation refresh does not look like an edit.
updated=$(git log -1 --format=%cd --date=format:'%B %-d, %Y')
UPDATED="$updated" perl -0pi -e \
  's/(<!-- LAST_UPDATED_START -->).*?(<!-- LAST_UPDATED_END -->)/$1$ENV{UPDATED}$2/s' "$out/index.html"
grep -qF "LAST_UPDATED_START -->$updated<!--" "$out/index.html"
echo "Staged in $out (last updated $updated)"
