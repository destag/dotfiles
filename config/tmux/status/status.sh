#!/usr/bin/env bash
set -u

segments_dir="${XDG_CONFIG_HOME:-$HOME/.config}/tmux/status/segments"
separator=' #[fg=#414868]·#[default] '
timeout_s=3

[[ -d $segments_dir ]] || exit 0

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Run all segments in parallel, each with a timeout, one output file per segment
i=0
for script in "$segments_dir"/*; do
  [[ -f $script && -x $script ]] || continue
  printf -v idx '%04d' "$i"
  (timeout "$timeout_s" "$script" > "$tmp/$idx" 2> /dev/null) &
  i=$((i + 1))
done
wait

# Join in order, skipping empty segments
out=''
for file in "$tmp"/*; do
  [[ -f $file ]] || continue
  text=$(< "$file")
  text=${text//$'\n'/ }
  [[ -n $text ]] || continue
  out+="${out:+$separator}$text"
done

printf '%s' "$out"
