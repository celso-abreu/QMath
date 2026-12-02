#!/usr/bin/env bash
set -euo pipefail

# Golden tests otherwise use Flutter's Ahem test font (rectangular glyphs).
# Load the actual Android typeface and Material icon font for useful reviews.
# These test-only downloads never become application assets.
FONT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/fonts"
ROBOTO_REVISION="3be84ecb1cb6f259e6766badc72d86fcb28f5232"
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
# Flutter's rounded/outlined icon variants use SDK-specific codepoints.
# Copy the matching SDK font instead of the older generic Material Icons TTF.
FLUTTER_BIN="$(command -v flutter)"
FLUTTER_ROOT_DIR="$(cd "$(dirname "$FLUTTER_BIN")/.." && pwd)"
MATERIAL_FONT="$FLUTTER_ROOT_DIR/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf"
if [[ ! -s "$MATERIAL_FONT" ]]; then
  flutter precache
fi
if [[ ! -s "$MATERIAL_FONT" ]]; then
  printf 'Material icon font not found at %s\n' "$MATERIAL_FONT" >&2
  exit 1
fi
cp "$MATERIAL_FONT" "$FONT_DIR/MaterialIcons-Regular.otf"

printf 'Review fonts ready in %s\n' "$FONT_DIR"
