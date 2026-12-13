#!/usr/bin/env bash
# Export images/social-preview.svg to the PNG shown when the site is shared.
# Uses Chrome, so the text is set in the site's Outfit font, and magick (ImageMagick).
set -euo pipefail
cd "$(dirname "$0")/.."
chrome=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# A taller window than needed: headless Chrome can paint slightly less than the requested height.
"$chrome" --headless --user-data-dir="$tmp/profile" --allow-file-access-from-files --hide-scrollbars \
  --force-device-scale-factor=1 --window-size=1200,900 --virtual-time-budget=3000 \
  --screenshot="$tmp/shot.png" "file://$PWD/images/social-preview.svg" 2>/dev/null
magick "$tmp/shot.png" -crop 1200x627+0+0 +repage -strip -alpha off images/social-preview.png
magick identify images/social-preview.png
