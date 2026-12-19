#!/usr/bin/env bash

CONFIG_DIR="$HOME/.config/nvim"
DOTFILES_CONFIG="$DOTFILES_DIR/config/nvim"

run mkdir -p "$(dirname "$CONFIG_DIR")"
run ln -sfn "$DOTFILES_CONFIG" "$CONFIG_DIR"
