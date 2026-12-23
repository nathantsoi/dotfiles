shell-help() {
  local topic="${1:-overview}"

  case "$topic" in
    overview|help)
      command cat <<'EOF'
Dotfiles shell help

Usage:
  shell-help                 Show this overview
  shell-help intro           Walk through the daily shell workflow
  shell-help prompt          Explain the prompt (Starship + fallback)
  shell-help keys            Show keybindings
  shell-help navigation      Directory movement, zoxide, and yazi
  shell-help search          Search, fzf, rgi, and file opening
  shell-help git             Git shortcuts, delta, and lazygit
  shell-help tmux            tmux, OSC 52 clipboard, and popups (sesh)
  shell-help tools           Modern CLI, mise, and lclaude tools
  shell-help doctor          Check installed tools and startup health

Fast start:
  shell-help intro           Guided daily workflow
  reload!                    Reload Zsh cleanly (exec zsh -l)
  z <partial-dir>            Jump with zoxide's frecency database (zi interactive)
  y                          Open Yazi file manager (cd on quit)
  lg                         Open Lazygit TUI (or Prefix+G in tmux)
  ff / rgi                   Fuzzy open file / live ripgrep -> $EDITOR
  Ctrl-R                     Atuin searchable Zsh history (local-only; self-hosted sync optional)
  Prefix + T                 sesh fuzzy tmux/zoxide session switcher popup
  lclaude                    Launch Claude Code against local/HPC gateway
EOF
      ;;
    intro|tutorial|walkthrough)
      command cat <<'EOF'
Shell walkthrough

1. Read the prompt (Starship + pure-Zsh fallback)
   Left: user(@host over SSH), truncated repo path, git branch/status.
   Right: non-zero exit code, Slurm job ID, pixi/conda/venv, AWS profile, duration, time.

2. Move around & browse files
   z src                     jump with zoxide (zi for interactive fzf picker)
   y                         launch Yazi file manager (cd's to selected dir on exit)
   cdf                       fuzzy-select a directory with eza tree preview
   groot                     jump to current git repo root

3. Find files, text, and history
   ff                        fuzzy-select file with bat preview -> $EDITOR
   rgi <query>               live ripgrep + fzf -> open at exact line in $EDITOR
   Ctrl-R                    Atuin fuzzy SQLite history (up/down = prefix search)
   Up / Down                 prefix history search

4. Inspect files & work in git
   ls / l / ll / la / lt     eza listings with icons and tree view
   b / bp                    bat with syntax highlighting (bp = --paging=never)
   lg                        Lazygit TUI (with delta diffs)
   gss / gd / gdc / glg      short status / diff / staged diff / graph

5. Terminal & multiplexer (Ghostty + tmux)
   Ghostty auto-syncs terminfo over SSH (ssh-terminfo)
   Prefix + T                sesh popup to jump between tmux & zoxide sessions
   Prefix + G / Prefix + /   floating lazygit / scratch shell popup
   Copy in tmux/Neovim       uses OSC 52 straight to macOS clipboard over SSH!

6. Runtimes & AI tools
   mise ls / mise use        manage CLI tools & Node/Python/Ruby versions
   conda / mamba             lazy-loaded on first use (0ms startup cost)
   uv / pixi                 fast Python & Conda-forge project tooling
   lclaude / hglm53flash     Claude Code against local/Slurm vLLM gateway

7. Validate setup
   shell-doctor              check tools, prompt mode, startup, and deferred items
EOF
      ;;
    prompt)
      command cat <<'EOF'
Prompt

Uses Starship (~/.config/starship.toml) with a Catppuccin Mocha Powerline theme when
installed, and falls back cleanly to a zero-dependency native Zsh Powerline
prompt if starship is unavailable.

Right prompt indicators:
  <exit code>                Last non-zero exit status
  slurm:<id>                 Active Slurm job ($SLURM_JOB_ID)
  pixi:<env>                 Active Pixi environment
  conda:<env>                Active non-base Conda environment
  venv:<name>                Active Python virtualenv
  took <dur>                 Commands taking >= 2s
  HH:MM                      Current time

Check active mode:
  shell-doctor
EOF
      ;;
    keys)
      command cat <<'EOF'
Keybindings

  Up / Down                  Prefix history search
  Ctrl-R                     Atuin history search (Enter selects, Tab/Esc edits)
  Ctrl-T                     fzf file picker (with bat preview)
  Alt-C                      fzf directory cd (with eza tree preview)
  Ctrl-X Ctrl-E              Edit the current command in $EDITOR (nvim/vim)
  Option-Left / Option-Right Move by word
  Tab                        fzf-tab fuzzy completion with live previews
EOF
      ;;
    navigation)
      command cat <<'EOF'
Navigation & File Browsing

  .. / ... / ....            cd up 1 / 2 / 3 levels
  -                          cd to previous directory
  up [n]                     cd up n levels
  mkcd <dir> / take <dir>    mkdir -p and cd into it
  z <query>                  zoxide frecency jump
  zi                         interactive zoxide + fzf jump
  y                          Yazi file manager (updates shell CWD on quit)
  cdf                        fuzzy-select directory and cd into it
  groot                      cd to git repo root
  path                       print PATH one entry per line
EOF
      ;;
    search)
      command cat <<'EOF'
Search and fuzzy finding

  rg <text>                  fast recursive content search
  search <text>              case-insensitive rg wrapper
  rgi [query]                interactive rg + fzf -> open at line in $EDITOR
  ff                         fuzzy-select a file and open it in $EDITOR
  ffind <name>               fd shortcut
  fh                         fuzzy-select a command from Zsh history
EOF
      ;;
    git)
      command cat <<'EOF'
Git & Lazygit

  lg                         Lazygit TUI (configured with delta diff pager)
  gss / gs                   git status -sb / git status
  gd / gdc                   git diff / cached diff (paged via delta)
  ga / gc / gco / gb         add / commit / checkout / branch
  glg / glog                 decorated commit graphs
  gpu / gpr / git-sync       push HEAD / pull --rebase / pull --rebase && push
  groot                      cd to current repo root

Modern git defaults (~/.config/git/common.gitconfig):
  delta pager, zdiff3 conflicts, histogram diff, rerere, fsmonitor,
  pull.rebase=true, fetch.prune=true, push.autoSetupRemote=true
EOF
      ;;
    tmux)
      command cat <<'EOF'
tmux & Ghostty

  Ctrl-h / j / k / l         Seamless navigation across Neovim splits & tmux panes
  Prefix + - / _ or |        Vertical / horizontal split (retains CWD)
  Prefix + T                 sesh + fzf popup session switcher
  Prefix + G                 Floating lazygit popup
  Prefix + /                 Floating scratch shell popup
  Prefix + g                 extrakto fuzzy picker for pane text/URLs/paths
  Prefix + C-k               Clear screen and scrollback history
  Prefix + E / Prefix + r    Edit / reload ~/.tmux.conf
  Prefix + S                 Toggle synchronize-panes
  Copy mode (v / y)          Copies via OSC 52 to local clipboard (works over SSH)
EOF
      ;;
    tools)
      command cat <<'EOF'
Modern CLI, Runtimes & AI

  ghostty                    GPU terminal with native SSH terminfo sync
  starship                   Fast Rust prompt (Catppuccin Mocha Powerline + Slurm/Conda)
  antidote                   Static Zsh plugin bundle (fzf-tab, autosuggestions, syntax)
  mise                       Unified runtime & rootless static CLI binary manager
  atuin                      Encrypted SQLite Zsh history (local-only; optional self-hosted sync)
  zoxide                     Frecency cd replacement (z / zi)
  yazi / lazygit / sesh      Async file manager / Git TUI / tmux session manager
  nvim / vim                 Neovim Lua config (OSC 52, fzf-lua, oil) + Vim fallback
  eza / bat / rg / fd        Modern ls / cat / grep / find
  delta / sd / ouch          Git diff pager / modern sed / archive extractor
  duf / dust / btm / tlrc    Disk / tree size / system monitor / tldr pages
  hyperfine / shellcheck     Benchmarking / shell script linting & shfmt
  tio / serial [baud]        Auto-reconnecting USB serial console (fzf port picker)
  uv / pixi / conda          Python/Conda-forge tooling (conda lazy-loaded)
  psclean / svcs / ports     Inspect listening ports/services and stop old processes
  lclaude / hglm53flash      Claude Code against local/Slurm vLLM gateway
EOF
      ;;
    doctor)
      shell-doctor
      ;;
    *)
      print -r -- "Unknown topic: $topic"
      print -r -- "Try: shell-help overview intro prompt keys navigation search git tmux tools doctor"
      return 1
      ;;
  esac
}

_doctor_one() {
  local label="$1"
  local command_name="$2"

  if (( $+commands[$command_name] )); then
    print -r -- "  ok   $label -> ${commands[$command_name]}"
  else
    print -r -- "  miss $label"
  fi
}

_doctor_any() {
  local label="$1"
  shift

  local command_name
  for command_name in "$@"; do
    if (( $+commands[$command_name] )); then
      print -r -- "  ok   $label -> ${commands[$command_name]} ($command_name)"
      return
    fi
  done

  print -r -- "  miss $label"
}

shell-doctor() {
  command cat <<'EOF'
Shell doctor

Required:
EOF
  _doctor_one zsh zsh
  _doctor_one git git
  _doctor_any editor nvim vim

  command cat <<'EOF'

Core modern stack:
EOF
  _doctor_one starship starship
  _doctor_one mise mise
  _doctor_one atuin atuin
  _doctor_one zoxide zoxide
  _doctor_one fzf fzf
  _doctor_one rg rg
  _doctor_any fd/fdfind fd fdfind
  _doctor_one eza eza
  _doctor_any bat/batcat bat batcat
  _doctor_one delta delta
  _doctor_one lazygit lazygit
  _doctor_one yazi yazi
  _doctor_one sesh sesh
  _doctor_one tmux tmux
  _doctor_one nvim nvim

  command cat <<'EOF'

Utilities & runtimes:
EOF
  _doctor_one gh gh
  _doctor_one jq jq
  _doctor_one yq yq
  _doctor_one sd sd
  _doctor_one hyperfine hyperfine
  _doctor_any tldr/tlrc tldr tlrc
  _doctor_one duf duf
  _doctor_one dust dust
  _doctor_one ncdu ncdu
  _doctor_one btm btm
  _doctor_one shellcheck shellcheck
  _doctor_one shfmt shfmt
  _doctor_one direnv direnv
  _doctor_one uv uv
  _doctor_one pixi pixi
  _doctor_one conda conda
  _doctor_one node node
  _doctor_one magick magick
  _doctor_one ffmpeg ffmpeg
  _doctor_one aws aws
  _doctor_one rclone rclone
  _doctor_one yt-dlp yt-dlp
  _doctor_one watchman watchman
  _doctor_one sqlite3 sqlite3
  _doctor_one tio tio
  _doctor_one claude claude

  command cat <<'EOF'

Prompt & plugins:
EOF
  if [[ "${DOTFILES_PROMPT_MODE:-}" == "starship" ]]; then
    print -r -- "  ok   Starship prompt is active"
  else
    print -r -- "  warn native Powerline-style fallback prompt is active"
  fi

  local _antidote_ok=false
  for _p in \
    "${XDG_DATA_HOME:-$HOME/.local/share}/antidote/antidote.zsh" \
    "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/antidote/share/antidote/antidote.zsh" \
    "/usr/local/opt/antidote/share/antidote/antidote.zsh"; do
    if [[ -r "$_p" ]]; then
      print -r -- "  ok   antidote -> $_p"
      _antidote_ok=true
      break
    fi
  done
  [[ "$_antidote_ok" == false ]] && print -r -- "  miss antidote"

  if (( $+commands[atuin] )); then
    local _atuin_session="${XDG_DATA_HOME:-$HOME/.local/share}/atuin/session"
    if [[ -s "$_atuin_session" ]]; then
      print -r -- "  ok   atuin self-hosted sync logged in (${ATUIN_SYNC_ADDRESS:-config})"
    else
      print -r -- "  ok   atuin local-only (Zsh only; see ~/.dotfiles/atuin/server.toml.example for self-hosted sync)"
    fi
  fi

  print -r -- $'\nDeferred (not installed; would improve UX)'
  if [[ -x "$HOME/.dotfiles/script/deferred-report" ]]; then
    "$HOME/.dotfiles/script/deferred-report"
  else
    print -r -- "  (run script/setup to generate the deferred report)"
  fi
}

alias zhelp='shell-help'
alias help-shell='shell-help'
alias '?'='shell-help'
