#!/usr/bin/env bash

set -euo pipefail

case "$(uname -s)" in
  Darwin)
    if command -v brew >/dev/null 2>&1; then
      brew install tmux reattach-to-user-namespace
    fi
    ;;
  Linux)
    if command -v apt-get >/dev/null 2>&1; then
      if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
        apt-get install -y tmux
      elif sudo -n true >/dev/null 2>&1; then
        sudo -n apt-get install -y tmux
      fi
    fi
    ;;
esac

# tmux plugins (loaded from tmux.conf when present)
plugin_dir="$HOME/.tmux/plugins"
if command -v git >/dev/null 2>&1 && [[ ! -d "$plugin_dir/extrakto" ]]; then
  mkdir -p "$plugin_dir"
  git clone --depth 1 https://github.com/laktak/extrakto "$plugin_dir/extrakto"
fi
