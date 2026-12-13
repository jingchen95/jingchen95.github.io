#!/usr/bin/env bash
# Re-render the CV page images shown in the CV window from files/Jing_Chen_CV.pdf.
# Needs pdftotext/pdftoppm (poppler) and cwebp (webp). Run it after replacing the PDF.
set -euo pipefail
cd "$(dirname "$0")/.."
pdf=files/Jing_Chen_CV.pdf
out=files/cv-pages

# The phone number and street address must never be published.
if pdftotext "$pdf" - | grep -nE '\+[0-9]{2}[ 0-9]{7,}|gatan|\b[0-9]{3} [0-9]{2}\b'; then
  echo "error: $pdf contains a phone number or street address; export a version without them." >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
pdftoppm -r 130 -png "$pdf" "$tmp/page"
mkdir -p "$out"
rm -f "$out"/page-*.webp
n=0
for png in "$tmp"/page-*.png; do
  n=$((n + 1))
  cwebp -quiet -q 82 "$png" -o "$out/page-$n.webp"
done
perl -pi -e "s/data-cv-pages=\"\\d+\"/data-cv-pages=\"$n\"/" index.html
echo "Rendered $n pages."
