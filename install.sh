#!/usr/bin/env bash
#
# Usage: ./install.sh [OPTIONS] [SCRIPT...]
#
# Options:
#   -n, --dry-run   Show commands without executing them.
#   -h, --help      Display this help message.
#
# Arguments:
#   SCRIPT          Optional script name(s) to run from setup.d.
#                   If omitted, all scripts are executed.

set -Eeuo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SETUP_DIR="$DOTFILES_DIR/setup.d"
DRY_RUN=0
ONLY=()

DISTRO="$(sed -n 's/^ID=//p' /etc/os-release | tr -d '"')"
DISTRO="${DISTRO:-unknown}"

run() {
  printf '+'
  printf ' %q' "$@"
  printf '\n'

  ((DRY_RUN)) || "$@"
}

usage() {
  sed -n '2,12s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 2
}

while (($#)); do
  case "$1" in
    -n | --dry-run)
      DRY_RUN=1
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*)
      die "unknown option: $1"
      ;;
    *)
      ONLY+=("$1")
      ;;
  esac
  shift
done

export DOTFILES_DIR DRY_RUN DISTRO
export -f run

for script in "$SETUP_DIR"/*.sh; do
  [[ -f $script ]] || continue

  name="$(basename "$script" .sh)"

  if ((${#ONLY[@]})); then
    matched=0

    for pattern in "${ONLY[@]}"; do
      if [[ $name == *"$pattern"* ]]; then
        matched=1
        break
      fi
    done

    ((matched)) || continue
  fi

  printf '\n==> Running %s\n' "$name"
  bash "$script"
done

printf '\n==> Installation complete.\n'
