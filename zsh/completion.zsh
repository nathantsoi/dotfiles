# Completion styling and fzf-tab previews.

# Case-insensitive matching for lowercase input
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# Pasting with tabs doesn't trigger completion
zstyle ':completion:*' insert-tab pending

zstyle ':completion:*' menu no
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' list-dirs-first true
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:messages' format '%F{purple}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches --%f'
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# fzf-tab configuration (falls back cleanly to menu select when fzf-tab isn't loaded)
if (( $+functions[_fzf-tab-complete] )); then
  zstyle ':fzf-tab:*' use-fzf-default-opts yes
  zstyle ':fzf-tab:*' switch-group '<' '>'
  if (( $+commands[eza] )); then
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=auto $realpath'
    zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always --icons=auto $realpath'
  fi
  if (( $+commands[bat] )); then
    zstyle ':fzf-tab:complete:(bat|cat|nvim|vim|less):*' fzf-preview 'bat --style=numbers --color=always --line-range=:120 $realpath 2>/dev/null || ls -la $realpath'
  fi
else
  zstyle ':completion:*' menu select
fi
