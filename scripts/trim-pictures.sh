#!/bin/sh
# Paints the pictures of the page "Decorations": a card for every style, and every thing by itself. Needs the wallpapers in build/media.
set -e
cd "$(dirname "$0")/.."; T=build/trim-pictures; rm -rf "$T"
sh tests/decor.sh cards "$T" & sh tests/decor.sh things "$T" & wait
for f in "$T"/style-*.jpg; do sips -Z 810 -s formatOptions 82 "$f" >/dev/null; done; cp "$T"/style-*.jpg "$T"/thing-*.heic Resources/trim/
