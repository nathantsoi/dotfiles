#!/usr/bin/env bash

set -euo pipefail

mode="${DOTFILES_INSTALL_MODE:-sudo}"

if [[ "$mode" == "sudo" ]]; then
  case "$(uname -s)" in
    Darwin)
      if command -v brew >/dev/null 2>&1; then
        brew list --formula tmux >/dev/null 2>&1 || brew install tmux || true
      fi
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
          apt-get install -y tmux || true
        elif sudo -n true >/dev/null 2>&1; then
          sudo -n apt-get install -y tmux || true
        fi
      fi
      ;;
  esac
fi

# tmux plugins (loaded from tmux.conf when present)
plugin_dir="$HOME/.tmux/plugins"
if command -v git >/dev/null 2>&1; then
  mkdir -p "$plugin_dir"
  for entry in \
    "extrakto|https://github.com/laktak/extrakto" \
    "tmux-resurrect|https://github.com/tmux-plugins/tmux-resurrect" \
    "tmux-continuum|https://github.com/tmux-plugins/tmux-continuum"; do
    IFS='|' read -r name url <<< "$entry"
    if [[ ! -d "$plugin_dir/$name" ]]; then
      git clone --depth 1 "$url" "$plugin_dir/$name" || true
    fi
  done
fi
