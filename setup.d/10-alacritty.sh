#!/usr/bin/env bash

if command -v alacritty > /dev/null 2>&1; then
  echo "Alacritty is already installed. Skipping."
else
  run sudo apt-get install -y alacritty
fi

CONFIG_DIR="$HOME/.config/alacritty"
DOTFILES_CONFIG="$DOTFILES_DIR/config/alacritty"

run mkdir -p "$(dirname "$CONFIG_DIR")"
run ln -sfn "$DOTFILES_CONFIG" "$CONFIG_DIR"
