#!/usr/bin/env bash

set -euo pipefail

if ! command -v nvim >/dev/null 2>&1; then
  echo "nvim is not installed yet; skipping Lazy plugin sync (vim fallback remains ready)" >&2
  exit 0
fi

# Ensure XDG_CONFIG_HOME is honored even before a fresh zsh session runs
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

if [[ ! -f "$XDG_CONFIG_HOME/nvim/init.lua" ]]; then
  echo "nvim config not linked at $XDG_CONFIG_HOME/nvim/init.lua; skipping plugin sync" >&2
  exit 0
fi

# Headless plugin sync; non-fatal when offline.
nvim --headless "+Lazy! sync" +qa </dev/null >/dev/null 2>&1 || true
