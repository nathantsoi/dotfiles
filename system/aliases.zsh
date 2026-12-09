# Fallback colorized ls via GNU coreutils (gls) only when eza is absent.
if ! (( $+commands[eza] )) && (( $+commands[gls] )); then
  alias ls="gls -F --color=auto"
  alias l="gls -lAh --color=auto"
  alias ll="gls -l --color=auto"
  alias la="gls -A --color=auto"
fi
