# Add only explicit completion/function directories to fpath (not every topic dir).
[[ -d "$ZSH/functions" ]] && fpath=("$ZSH/functions" $fpath)
[[ -d "$HOME/.zfunc" ]] && fpath=("$HOME/.zfunc" $fpath)
[[ -d "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions" ]] && fpath=("${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions" $fpath)
if [[ -n "${HOMEBREW_PREFIX:-}" && -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]]; then
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fi
typeset -U fpath
