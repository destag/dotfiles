#!/usr/bin/env bash

if command -v batcat > /dev/null 2>&1; then
  echo "bat is already installed. Skipping."
else
  run sudo apt-get install -y bat
fi

run mkdir -p "$HOME/.config"
run ln -sfn "$DOTFILES_DIR/config/bat" "$HOME/.config/bat"

run batcat cache --build
