#!/usr/bin/env bash
# Write the JC monogram files and every favicon from the two shapes below.
# Needs rsvg-convert (librsvg) and magick (ImageMagick).
set -euo pipefail
cd "$(dirname "$0")/.."

# Main mark, 8 x 8 modules: strokes and gaps are one module, and the J is centred in the C.
# The header in index.html uses the same two paths.
C='M8 0H2.293L0 2.293V8H8V7H1V2.707L2.707 1H8Z'
J='M6 2V4.707L4.707 6H3V5H4.293L5 4.293V2Z'
# Small mark, 7 x 7 modules: with its half-module margin, strokes fall on whole pixels at 16, 32 and 48 px.
SMALL_C='M7 0H1.793L0 1.793V7H7V6H1V2.207L2.207 1H7Z'
SMALL_J='M5 2V4.207L4.207 5H2.5V4H3.793L4 3.793V2Z'
LIGHT='#fafaf7' DARK='#111111'

mark() { # fill
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8" width="800" height="800" fill="%s"><title>JC</title><path d="%s"/><path d="%s"/></svg>\n' "$1" "$C" "$J"
}
favicon() { # background fill
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-.5 -.5 8 8" width="256" height="256"><rect x="-.5" y="-.5" width="8" height="8" rx="1" fill="%s"/><g fill="%s"><path d="%s"/><path d="%s"/></g></svg>\n' "$1" "$2" "$SMALL_C" "$SMALL_J"
}
tile() { # background fill corner-radius size module-in-px file
  local box pad
  box=$(echo "scale=6; $4/$5" | bc); pad=$(echo "scale=6; ($box-8)/2" | bc)
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-%s -%s %s %s"><rect x="-%s" y="-%s" width="%s" height="%s" rx="%s" fill="%s"/><g fill="%s"><path d="%s"/><path d="%s"/></g></svg>' \
    "$pad" "$pad" "$box" "$box" "$pad" "$pad" "$box" "$box" "$3" "$1" "$2" "$C" "$J" | rsvg-convert -w "$4" -h "$4" -o "$6"
}

mark "$DARK" > images/logo/jc-monogram.svg
mark "$LIGHT" > images/logo/jc-monogram-light.svg
favicon "$LIGHT" "$DARK" > favicon.svg
favicon "$DARK" "$LIGHT" > favicon-dark.svg
for size in 16 32 48 96; do rsvg-convert -w $size -h $size favicon.svg -o favicon-${size}x$size.png; done
magick favicon-16x16.png favicon-32x32.png favicon-48x48.png favicon.ico
# iOS rounds the corners itself.
tile "$LIGHT" "$DARK" 0 180 15 apple-touch-icon.png
tile "$DARK" "$LIGHT" 0 180 15 apple-touch-icon-dark.png
tile "$LIGHT" "$DARK" 2 192 16 icon-192.png
tile "$LIGHT" "$DARK" 2 512 40 icon-512.png
tile "$DARK" "$LIGHT" 2 512 40 icon-512-dark.png
tile "$LIGHT" "$DARK" 2 1024 80 icon-1024.png
