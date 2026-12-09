#!/usr/bin/env bash
#
# Homebrew package installation via Brewfile. Shared-prefix aware via script/brew.lib.

set -euo pipefail

DOTFILES_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$(uname -s)" != "Darwin" ]]; then
  exit 0
fi

if [[ "${DOTFILES_INSTALL_MODE:-sudo}" == "user" ]]; then
  exit 0
fi

# shellcheck source=../script/brew.lib
source "$DOTFILES_ROOT/script/brew.lib"

if ! setup_brew; then
  echo "Homebrew is not usable (not installed, root-owned prefix, or a shared prefix without sudo); run script/setup first" >&2
  exit 0
fi

brew bundle --file="$DOTFILES_ROOT/homebrew/Brewfile" --no-upgrade
