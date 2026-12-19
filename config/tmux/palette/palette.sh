#!/usr/bin/env bash

set -euo pipefail

palette_pane=$(
  tmux list-panes -a -F '#{pane_id} #{pane_title}' |
    awk '$2 == "tmux-palette" { print $1; exit }'
)

if [[ -n $palette_pane ]]; then
  tmux kill-pane -t "$palette_pane"
else
  tmux new-pane \
    -O \
    -x 70% \
    -y 70% \
    -X 15% \
    -Y 15% \
    -T "tmux-palette" \
    "$HOME/.config/tmux/palette/menu.sh"
fi
