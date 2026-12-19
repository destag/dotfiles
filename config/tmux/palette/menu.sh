#!/usr/bin/env bash

set -euo pipefail

export FZF_DEFAULT_OPTS="
  --height=100%
  --layout=reverse
  --border=none
  --separator='─'
  --padding=1,3
  --margin=0
  --info=inline-right
  --prompt='  › '
  --pointer='▌'
  --marker='✓'
  --no-scrollbar
  --color=fg:#c0caf5,bg:#1a1b26
  --color=fg+:#c0caf5,bg+:#292e42
  --color=hl:#7aa2f7,hl+:#7dcfff
  --color=prompt:#7aa2f7
  --color=pointer:#7aa2f7
  --color=marker:#9ece6a
  --color=info:#565f89
  --color=header:#565f89
  --color=spinner:#e0af68
  --color=gutter:#1a1b26
  --color=separator:#414868
  --color=border:#414868
  --color=footer:#565f89
"

palette_dir="${XDG_CONFIG_HOME:-$HOME/.config}/tmux/palette"
commands_dir="$palette_dir/commands"

[[ -d $commands_dir ]] || exit 1

mapfile -t commands < <(
  for command in "$commands_dir"/*; do
    [[ -x $command && -f $command ]] || continue
    basename "$command"
  done | sort
)

((${#commands[@]})) || exit 0

selected=$(
  printf '%s\n' "${commands[@]}" |
    fzf \
      --reverse \
      --border=none \
      --padding=1,2 \
      --prompt='palette > ' \
      --no-info \
      --no-scrollbar \
      --height=100% \
      --cycle
) || exit 0

[[ -n $selected ]] || exit 0

exec "$commands_dir/$selected"
