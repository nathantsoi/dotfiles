# Modern cross-platform shell aliases & interactive helpers (macOS + Linux/HPC).
# Keep private IPs, hostnames, port-knocking, or MAC addresses out of git:
# configure SSH hosts/ProxyJump in ~/.ssh/config.local and local vars in
# ~/.dotfiles/zsh/user-config.zsh.local.

alias reload!='exec zsh -l'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias path='print -l $path'
alias h='history 1'
alias mkdir='mkdir -p'

# Modern file listing (eza)
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first --icons=auto'
  alias l='eza -lah --group-directories-first --icons=auto'
  alias ll='eza -lh --group-directories-first --icons=auto'
  alias la='eza -la --group-directories-first --icons=auto'
  alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
  alias tree='eza --tree --group-directories-first --icons=auto'
fi

# Modern search & viewing (rg, fd, bat, delta)
if (( $+commands[rg] )); then
  alias rgrep='rg'
fi

if (( $+commands[fd] )); then
  alias ffind='fd'
elif (( $+commands[fdfind] )); then
  alias ffind='fdfind'
fi

if (( $+commands[bat] )); then
  alias b='bat'
  alias bp='bat --paging=never'
elif (( $+commands[batcat] )); then
  alias b='batcat'
  alias bp='batcat --paging=never'
fi

if (( $+commands[delta] )); then
  pdiff() { delta "$1" "$2" }
fi

# Modern TUIs & editor
if (( $+commands[nvim] )); then
  alias v='nvim'
  alias vi='nvim'
  alias vim='nvim'
fi

if (( $+commands[lazygit] )); then
  alias lg='lazygit'
fi

# Yazi file manager wrapper: changes shell CWD to the directory exited in Yazi
if (( $+commands[yazi] )); then
  y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
      builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
  }
fi

# Cross-platform clipboard helpers
clipcopy() {
  if (( $+commands[pbcopy] )); then
    pbcopy
  elif (( $+commands[wl-copy] )); then
    wl-copy
  elif (( $+commands[xclip] )); then
    xclip -selection clipboard
  elif (( $+commands[xsel] )); then
    xsel --clipboard --input
  else
    print -u2 "clipcopy: no clipboard tool found (pbcopy/wl-copy/xclip/xsel)"
    return 1
  fi
}

clippaste() {
  if (( $+commands[pbpaste] )); then
    pbpaste
  elif (( $+commands[wl-paste] )); then
    wl-paste
  elif (( $+commands[xclip] )); then
    xclip -selection clipboard -o
  elif (( $+commands[xsel] )); then
    xsel --clipboard --output
  else
    print -u2 "clippaste: no clipboard tool found (pbpaste/wl-paste/xclip/xsel)"
    return 1
  fi
}

# Directory helpers
mkcd() {
  command mkdir -p "$1" && cd "$1"
}

take() {
  mkcd "$@"
}

up() {
  local count="${1:-1}"
  local target=""
  while (( count-- > 0 )); do
    target+="../"
  done
  cd "$target"
}

groot() {
  local root
  root=$(command git rev-parse --show-toplevel 2>/dev/null) && cd "$root"
}

# Fuzzy workflows (fzf + fd + rg + bat/eza previews)
cdf() {
  local dir preview_cmd='ls -la {}'
  (( $+commands[eza] )) && preview_cmd='eza --tree --level=2 --color=always --icons=auto {}'
  if (( $+commands[fd] )); then
    dir=$(fd --type d --hidden --follow --exclude .git 2>/dev/null | fzf --preview "$preview_cmd") && cd "$dir"
  else
    dir=$(command find . -type d 2>/dev/null | fzf --preview "$preview_cmd") && cd "$dir"
  fi
}

ff() {
  local file preview_cmd='head -n 100 {}'
  (( $+commands[bat] )) && preview_cmd='bat --style=numbers --color=always --line-range=:200 {}'
  if (( $+commands[fd] )); then
    file=$(fd --type f --hidden --follow --exclude .git 2>/dev/null | fzf --preview "$preview_cmd")
  elif (( $+commands[rg] )); then
    file=$(rg --files --hidden --follow --glob '!.git/*' 2>/dev/null | fzf --preview "$preview_cmd")
  else
    file=$(command find . -type f 2>/dev/null | fzf --preview "$preview_cmd")
  fi
  [[ -n "$file" ]] && ${EDITOR:-nvim} "$file"
}

# Interactive live ripgrep + fzf opener (jumps straight to matching line in $EDITOR)
rgi() {
  if ! (( $+commands[rg] )) || ! (( $+commands[fzf] )); then
    print -u2 "rgi: requires rg and fzf"
    return 1
  fi
  local selected file line preview_cmd='sed -n "$(( {2} > 5 ? {2} - 5 : 1 )),$(( {2} + 25 ))p" {1}'
  (( $+commands[bat] )) && preview_cmd='bat --color=always --highlight-line {2} --line-range "$(( {2} > 10 ? {2} - 10 : 1 )):+40" {1}'
  selected=$(
    rg --color=always --line-number --no-heading --smart-case "${*:-}" 2>/dev/null \
      | fzf --ansi --delimiter : \
            --preview "$preview_cmd" \
            --preview-window 'up:60%:border-bottom'
  ) || return 0
  file="${selected%%:*}"
  line="${${selected#*:}%%:*}"
  [[ -n "$file" ]] && ${EDITOR:-nvim} "+${line:-1}" "$file"
}

fh() {
  print -rl -- ${(f)"$(fc -l 1)"} | fzf | sed 's/ *[0-9]* *//'
}

# Safe move without overwriting an existing destination
move() {
  local suffix=0 src="$1" dst="$2" srcfilename filename extension dirname
  srcfilename=$(basename "$src")
  if [[ -d "$dst" && "$dst" == */ ]] || [[ ! -d "$src" && -d "$dst" ]]; then
    dst="${dst%/}/${srcfilename}"
  fi

  filename=$(basename "$dst")
  extension="${filename##*.}"
  filename="${filename%.*}"
  dirname=$(dirname "$dst")
  while [[ -e "$dst" ]]; do
    dst="${dirname}/${filename}-$((++suffix))"
    if [[ "$filename" != "$extension" ]]; then
      dst="${dst}.${extension}"
    fi
  done
  mv -v "$src" "$dst"
}

# Utilities
ggrep() { git grep "$@" }
grepr() { rg "$@" }

if (( $+commands[sha256sum] )); then
  alias sha256='sha256sum'
else
  alias sha256='shasum -a 256'
fi

fmtjson() {
  if (( $+commands[jq] )); then
    clippaste | jq . | clipcopy
  else
    clippaste | python3 -m json.tool | clipcopy
  fi
}

alias curlc='curl -C - -o'
alias dsp='docker system prune -a'
alias adbcap='adb shell screencap -p | perl -pe "s/\x0D\x0A/\x0A/g" > screen.png'

# SSH local port tunnel: tp <host> <port> [remote_port]
tp() {
  local host="$1" local_port="$2" remote_port="${3:-$2}"
  ssh -L "${local_port}:127.0.0.1:${remote_port}" -N "$host"
}

# Mirror helpers
ms() { mirror server }
mc() { mirror client -h "$@" }

# Python debugger shortcut
python3d() { python3 -m pdb -c continue "$@" }

# USB serial console helper via tio (falls back to screen):
#   serial              auto-connects if 1 USB serial port is present, or opens fzf picker
#   serial 9600         same, overriding baud rate
#   serial [tio args]   forwards directly to tio (e.g. serial -b 9600 /dev/cu.usbserial-0001)
serial() {
  local baud="" port=""
  local -a ports=()

  if (( $# == 1 )) && [[ "$1" == <-> ]]; then
    baud="$1"
    shift
  fi

  if (( $# > 0 )); then
    if (( $+commands[tio] )); then
      tio "$@"
      return
    elif (( $+commands[screen] )) && [[ -c "$1" ]]; then
      screen "$1" "${2:-115200}"
      return
    else
      print -u2 "serial: tio is not installed (run: script/setup or brew install tio)"
      return 1
    fi
  fi

  if [[ "$(uname -s)" == "Darwin" ]]; then
    ports=( /dev/cu.usb*(N) /dev/cu.SLAB*(N) /dev/cu.wch*(N) )
    ports=( ${(u)ports} )
  else
    ports=( /dev/serial/by-id/*(N) )
    (( ${#ports} == 0 )) && ports=( /dev/ttyUSB*(N) /dev/ttyACM*(N) )
  fi

  if (( ${#ports} == 0 )); then
    print -u2 "serial: no USB serial device detected"
    (( $+commands[tio] )) && tio --list
    return 1
  elif (( ${#ports} == 1 )); then
    port="${ports[1]}"
  elif (( $+commands[fzf] )); then
    port=$(print -rl -- "${ports[@]}" | fzf --height=~40% --layout=reverse --prompt='serial> ') || return 0
  else
    print -u2 "serial: multiple ports found; pass one explicitly:"
    print -rl -- "  ${^ports[@]}" >&2
    return 1
  fi

  [[ -n "$port" ]] || return 0

  if (( $+commands[tio] )); then
    if [[ -n "$baud" ]]; then
      tio -b "$baud" "$port"
    else
      tio "$port"
    fi
  elif (( $+commands[screen] )); then
    print -u2 "serial: tio not found; falling back to screen (Ctrl-A K to quit)"
    screen "$port" "${baud:-115200}"
  else
    print -u2 "serial: neither tio nor screen is installed"
    return 1
  fi
}

# Process & service inventory / interactive cleanup (~/.dotfiles/bin/psclean)
alias svcs='psclean status'
alias ports='psclean ports'

# macOS-only helpers (guarded cleanly so Linux never gets broken aliases)
if [[ "$(uname -s)" == "Darwin" ]]; then
  alias lsusb='system_profiler SPUSBDataType'
fi
