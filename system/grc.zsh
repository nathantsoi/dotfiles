# GRC colorizes common unix commands when available (no slow `brew --prefix` call).
if (( $+commands[grc] )); then
  if [[ -r "${HOMEBREW_PREFIX:-/opt/homebrew}/etc/grc.sh" ]]; then
    source "${HOMEBREW_PREFIX:-/opt/homebrew}/etc/grc.sh"
  elif [[ -r "/usr/local/etc/grc.sh" ]]; then
    source "/usr/local/etc/grc.sh"
  elif [[ -r "/etc/grc.zsh" ]]; then
    source "/etc/grc.zsh"
  fi
fi
