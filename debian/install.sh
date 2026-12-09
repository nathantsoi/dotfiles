#!/usr/bin/env bash
#
# Minimal Debian/Ubuntu system bootstrap (CLI binaries & runtimes are handled by Mise).

set -euo pipefail

if [[ "${DOTFILES_INSTALL_MODE:-sudo}" == "user" ]]; then
  echo "Skipping apt installs; install mode is user-local"
  exit 0
fi

if ! command -v apt-get >/dev/null 2>&1; then
  exit 0
fi

if [[ ${EUID:-$(id -u)} -ne 0 ]] && ! sudo -n true >/dev/null 2>&1; then
  echo "Skipping apt installs; no sudo/root access"
  exit 0
fi

apt_install() {
  if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    apt-get "$@"
  else
    sudo -n apt-get "$@"
  fi
}

apt_install update

for package in \
  bash build-essential ca-certificates cmake curl fontconfig fonts-firacode \
  git ncdu python3 sqlite3 tmux tree unzip vim zsh; do
  apt_install install -y "$package" || true
done
