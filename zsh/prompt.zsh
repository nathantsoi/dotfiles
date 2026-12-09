# Prompt configuration: Starship primary, lightweight native Zsh Powerline fallback.

autoload -Uz add-zsh-hook

_dotfiles_set_title() {
  (( $+functions[title] )) && title "zsh" "%m" "%55<...<%~"
}
add-zsh-hook precmd _dotfiles_set_title

if [[ "${TERM:-}" != "dumb" ]] && (( $+commands[starship] )); then
  local _starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/starship.zsh"
  if [[ ! -s "$_starship_cache" || "${commands[starship]}" -nt "$_starship_cache" ]]; then
    mkdir -p "${_starship_cache:h}"
    starship init zsh --print-full-init >| "$_starship_cache"
  fi
  source "$_starship_cache"
  unset _starship_cache
  export DOTFILES_PROMPT_MODE="starship"
  return 0
fi

# Native Powerline-style fallback when starship is not yet installed.
autoload -U colors && colors
setopt PROMPT_SUBST

if [[ "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" == *[Uu][Tt][Ff]-8* || "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" == *[Uu][Tt][Ff]8* ]]; then
  POWERLINE_LEFT_SEPARATOR=$'\ue0b0'
else
  POWERLINE_LEFT_SEPARATOR='>'
fi
POWERLINE_USER_BG=${POWERLINE_USER_BG:-25}
POWERLINE_USER_FG=${POWERLINE_USER_FG:-white}
POWERLINE_CWD_BG=${POWERLINE_CWD_BG:-240}
POWERLINE_CWD_FG=${POWERLINE_CWD_FG:-white}
POWERLINE_GIT_BG=${POWERLINE_GIT_BG:-235}
POWERLINE_GIT_FG=${POWERLINE_GIT_FG:-250}

_prompt_text() {
  print -P -- "$1"
}

_prompt_segment() {
  local bg="$1" fg="$2" text="$3"
  [[ -z "$text" ]] && return
  print -n "%K{$bg}%F{$fg} ${text} %k%F{$bg}${POWERLINE_LEFT_SEPARATOR}%f"
}

_prompt_identity() {
  if [[ -n "$SSH_CONNECTION" ]]; then
    _prompt_text "%n@%m"
  else
    _prompt_text "%n"
  fi
}

_prompt_git_branch() {
  command git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return

  local branch dirty ahead behind git_status
  branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null)
  [[ -n "$branch" ]] || branch=$(command git rev-parse --short HEAD 2>/dev/null)
  [[ -n "$branch" ]] || return

  git_status=$(command git status --porcelain=v1 --branch 2>/dev/null)
  [[ "$git_status" == *$'\n'* ]] && dirty=" *"
  [[ "$git_status" == '## '*"ahead "* ]] && ahead=" ↑"
  [[ "$git_status" == '## '*"behind "* ]] && behind=" ↓"

  print -r -- "git:${branch}${dirty}${ahead}${behind}"
}

_prompt_left() {
  _prompt_segment "$POWERLINE_USER_BG" "$POWERLINE_USER_FG" "$(_prompt_identity)"
  _prompt_segment "$POWERLINE_CWD_BG" "$POWERLINE_CWD_FG" "%~"
  _prompt_segment "$POWERLINE_GIT_BG" "$POWERLINE_GIT_FG" "$(_prompt_git_branch)"
  print -n " "
}

_prompt_exit_status() {
  local exit_code="$1"
  (( exit_code == 0 )) && return
  print -n "%F{red}${exit_code}%f "
}

_prompt_runtime() {
  local parts=()
  [[ -n "$SLURM_JOB_ID" ]] && parts+=("slurm:$SLURM_JOB_ID")
  [[ -n "$PIXI_ENVIRONMENT_NAME" ]] && parts+=("pixi:$PIXI_ENVIRONMENT_NAME")
  [[ -n "$CONDA_DEFAULT_ENV" && "$CONDA_DEFAULT_ENV" != "base" ]] && parts+=("conda:$CONDA_DEFAULT_ENV")
  [[ -n "$VIRTUAL_ENV" ]] && parts+=("venv:${VIRTUAL_ENV:t}")
  [[ -n "$AWS_PROFILE" ]] && parts+=("aws:$AWS_PROFILE")
  (( ${#parts} )) && print -n "%F{244}${(j: :)parts}%f "
}

_prompt_right() {
  local last_status="$?"
  _prompt_exit_status "$last_status"
  _prompt_runtime
  print -n "%F{244}%D{%H:%M}%f"
}

PROMPT='$(_prompt_left)'
RPROMPT='$(_prompt_right)'
export DOTFILES_PROMPT_MODE="native-fallback"
