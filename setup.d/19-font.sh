#!/usr/bin/env bash

set -Eeuo pipefail

FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"

if fc-list | grep -q "JetBrainsMono Nerd Font Mono"; then
  echo "JetBrainsMono Nerd Font is already installed. Skipping."
  exit 0
fi

run mkdir -p "$FONT_DIR"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

run curl -fL \
  https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
  -o "$TEMP_DIR/JetBrainsMono.tar.xz"

run tar -xf "$TEMP_DIR/JetBrainsMono.tar.xz" \
  -C "$TEMP_DIR" \
  --wildcards '*NerdFontMono-*.ttf'

run install -m 0644 "$TEMP_DIR"/*NerdFontMono-*.ttf "$FONT_DIR/"

run fc-cache -f "$FONT_DIR"
