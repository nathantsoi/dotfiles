# Recover terminal input & TTY state after dropped SSH/tmux sessions or crashed TUIs.
# Uses zsh's built-in `ttyctl -f` + a `precmd` hook instead of wrapping `ssh()` directly
# so Ghostty's `ssh-env` / `ssh-terminfo` wrapper (`ghostty +ssh`) remains intact.

# Freeze sane TTY settings so zsh automatically restores termios after any command
# that exits abnormally (e.g. dropped SSH leaving raw mode / no-echo behind).
if [[ -o interactive && -t 0 ]]; then
  ttyctl -f
fi

_dotfiles_reset_terminal_modes() {
  local last_status=$?
  if [[ -t 1 && "${TERM:-}" != "dumb" ]]; then
    # Disable mouse tracking & focus reporting (X10, cell, all-motion, focus, UTF-8, SGR, urxvt, SGR-pixel)
    printf '\e[?1000l\e[?1002l\e[?1003l\e[?1004l\e[?1005l\e[?1006l\e[?1015l\e[?1016l'
    # Exit alt screen (1047l avoids restoring a stale cursor), disable bracketed paste,
    # reset modifyOtherKeys & Kitty keyboard protocol, restore normal cursor keys & visibility
    printf '\e[?1047l\e[?2004l\e[>4;0m\e[<99u\e[?1l\e[?25h'
  fi
  return $last_status
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _dotfiles_reset_terminal_modes
