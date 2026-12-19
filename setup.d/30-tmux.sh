#!/usr/bin/env bash

if command -v tmux > /dev/null 2>&1; then
  echo "tmux is already installed. Skipping."
else
  run pacstall -I tmux
fi

run mkdir -p "$HOME/.config"
run ln -sfn "$DOTFILES_DIR/config/tmux" "$HOME/.config/tmux"
