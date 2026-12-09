#!/usr/bin/env bash

set -euo pipefail

mode="${DOTFILES_INSTALL_MODE:-sudo}"
[[ "$mode" == "sudo" ]] || exit 0

case "$(uname -s)" in
  Darwin)
    if command -v brew >/dev/null 2>&1; then
      brew list --formula watchman >/dev/null 2>&1 || brew install watchman || true
    fi
    ;;
  Linux)
    if command -v apt-get >/dev/null 2>&1; then
      if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
        apt-get install -y watchman || true
      elif sudo -n true >/dev/null 2>&1; then
        sudo -n apt-get install -y watchman || true
      fi
    fi
    ;;
esac
