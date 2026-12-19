#!/usr/bin/env bash

set -Eeuo pipefail

if ! command -v apt-get &> /dev/null; then
  echo "apt-get is required" >&2
  exit 1
fi

run sudo apt-get update
run sudo apt-get install -y jq age
