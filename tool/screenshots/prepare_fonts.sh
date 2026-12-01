#!/usr/bin/env bash
set -euo pipefail

# Golden tests otherwise use Flutter's Ahem test font (rectangular glyphs).
# Load the actual Android typeface and Material icon font for useful reviews.
# These test-only downloads never become application assets.
FONT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/fonts"
ROBOTO_REVISION="3be84ecb1cb6f259e6766badc72d86fcb28f5232"
ICONS_REVISION="10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7"

mkdir -p "$FONT_DIR"

download() {
  local url="$1"
  local output="$2"
  if [[ ! -s "$output" ]]; then
    curl --fail --location --silent --show-error --retry 3 "$url" --output "$output"
  fi
}

download \
  "https://raw.githubusercontent.com/google/fonts/${ROBOTO_REVISION}/ofl/roboto/Roboto%5Bwdth%2Cwght%5D.ttf" \
  "$FONT_DIR/Roboto.ttf"
download \
  "https://raw.githubusercontent.com/google/fonts/${ROBOTO_REVISION}/ofl/roboto/OFL.txt" \
  "$FONT_DIR/Roboto-LICENSE.txt"
download \
  "https://raw.githubusercontent.com/google/material-design-icons/${ICONS_REVISION}/font/MaterialIcons-Regular.ttf" \
  "$FONT_DIR/MaterialIcons-Regular.ttf"
download \
  "https://raw.githubusercontent.com/google/material-design-icons/${ICONS_REVISION}/LICENSE" \
  "$FONT_DIR/MaterialIcons-LICENSE.txt"

printf 'Review fonts ready in %s\n' "$FONT_DIR"
