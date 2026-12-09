# Dotfiles

Modern cross-platform dotfiles for **macOS** and **Linux / no-root HPC clusters**, styled with **Catppuccin Mocha** across Ghostty, Zsh, Antidote, Starship, Mise, Atuin, Zoxide, Neovim, tmux, `delta`, `lazygit`, `yazi`, `fzf`, and `sesh`.

## Install

```sh
git clone git@github.com:nathantsoi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
sudo -v   # optional; omit on shared/no-root Linux servers
script/setup
script/doctor
```

- **Install mode (sticky):** The first run records `sudo` or `user` in `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/install-mode` and reuses it on later runs (`DOTFILES_INSTALL_MODE=user|sudo script/setup` overrides).
- **macOS:** Uses `homebrew/Brewfile` (system tools, `ghostty`, `font-jetbrains-mono-nerd-font`, `miniforge`) + `config/mise/config.toml` for cross-platform CLI tools and runtimes.
- **Linux without sudo:** Skips `apt-get`, installs **Mise** user-locally (`~/.local/bin/mise`) for prebuilt static binaries (`config/mise/config.toml`), installs Miniforge + conda-forge `zsh`, and adds a guarded `exec zsh` to `~/.bashrc` / `~/.bash_profile`.

---

## Commands & Workflows

You can pull up the built-in cheat sheet in any shell with `shell-help` (or `?`) and `shell-help intro`.

### 1. Navigation & File Browsing (`z` vs `j`, `y`, `eza`)

- **`z` vs `j` (and `zi` vs `ji`) — identical:**
  - `z` is **Zoxide** (a fast Rust replacement for Oh My Zsh's `z`) that learns the directories you visit most ("frecency").
  - `j` ("jump") is an alias (`alias j='z'`, `alias ji='zi'`) kept for `j` muscle memory.
  - **`z foo`** / **`j foo`** jumps immediately to your top matching directory.
  - **`zi`** / **`ji`** opens an interactive `fzf` picker over your Zoxide history.
- **`y` (Yazi file manager):** Fast TUI file browser with previews. Press `Enter` to open files, `z` inside Yazi to jump via Zoxide, **`q`** to quit and **`cd` your shell into the directory you navigated to** (or `Q` to quit without changing directory).
- **`cdf`:** Fuzzy-find any subdirectory under `.` (with an `eza` tree preview) and `cd` into it.
- **`groot`:** Jump straight to the root of the current Git repository.
- **`..` / `...` / `....` / `up <n>` / `-` / `mkcd <dir>` (or `take <dir>`):** Quick parent, previous, and create-and-enter directory shortcuts.
- **`ls` / `l` / `ll` / `la` / `lt` / `tree`:** Powered by **`eza`** (directories first, Nerd Font icons; `lt` shows a 2-level tree).

### 2. Shell Completion, Suggestions & History

- **Grey inline text (`zsh-autosuggestions`):** Predicted from your history as you type.
  - **`→`** (or `Ctrl+E`) accepts the entire grey suggestion.
  - **`⌥→`** (`Option + Right`) accepts one word at a time.
- **`Tab` (`fzf-tab`):** Fuzzy completion menu with live `eza`/`bat` previews. Type to filter, `↑`/`↓` to move, **`Enter`** to insert (`Esc` cancels).
- **`Up` / `Down`:** Instant prefix history search matching what you have already typed.
- **`Ctrl+R` (`Atuin`):** Local-only SQLite fuzzy history search (Zsh only; Bash is never hooked, zero cloud contact, `update_check = false`). Press `Ctrl+R` repeatedly to cycle filter scopes (`global` / `host` / `session` / `directory`); **`Enter`** puts the command on your prompt to review before running. For free self-hosted master/client E2EE sync over Tailscale/LAN or SSH `RemoteForward`, see [`atuin/server.toml.example`](atuin/server.toml.example).
- **`Ctrl+T` / `Alt+C`:** `fzf` file path inserter (with `bat` preview) / `fzf` directory `cd` (with `eza` preview).
- **`Ctrl+X Ctrl+E`:** Edit the current command line in Neovim.
- **`reload!`:** Cleanly restarts Zsh (`exec zsh -l`).

### 3. Searching, Viewing & Editing (`ff`, `rgi`, `bat`, `nvim`)

- **`ff`:** Fuzzy-find a file (`fd` + `bat` syntax preview) and open it in Neovim.
- **`rgi [query]`:** Live **ripgrep** + `fzf` content search with highlighted line preview → opens Neovim directly at the matching line.
- **`rg` / `search <pattern>` / `fd` (`ffind`):** Fast content and filename search respecting `.gitignore`.
- **`b <file>` / `bp <file>`:** **`bat`** syntax-highlighted viewer (`bp` = `--paging=never`). `man <cmd>` also uses `bat` for colorized man pages.
- **`nvim` (`v` / `vi` / `e [path]`):** Catppuccin Mocha Lua Neovim ([`config/nvim/`](config/nvim/)) with `lazy.nvim`, `treesitter`, `gitsigns`, `lualine`, LSP/Mason, native OSC 52 clipboard over SSH, and a lean zero-plugin `vim` fallback ([`vim/vimrc.symlink`](vim/vimrc.symlink)):
  - `<C-p>` or `<Space>ff` — fuzzy find files (`fzf-lua`)
  - `<Space>fg` — live grep across project
  - `<Space>fb` / `<S-h>` / `<S-l>` / `<Space>bd` — list / prev / next / close buffers
  - `<Space>gs` — fuzzy Git status
  - **`-`** — **Oil** file explorer (browse, rename, or delete files like editing a buffer)
  - **`Ctrl-h/j/k/l`** — seamlessly move across Neovim splits and tmux panes
  - Pause after **`<Space>`** — `which-key` shows available shortcuts.

### 4. Git & Diffs (`lg`, `delta`, modern defaults)

- **`lg` (Lazygit):** Full Git TUI (stage individual lines/hunks, interactive rebase, branches, stashes, commits) with `delta` diffs.
- **`gd` / `gdc`:** `git diff` / staged diff automatically paged through **`delta`** (`n` / `N` jumps between files/hunks).
- **`pdiff <a_file> <b_file>`:** Syntax-highlighted diff of any two files via `delta`.
- **`gss` / `glg` / `glog` / `gpr` / `gpu` / `git-sync`:** Short status, commit graphs, `pull --rebase`, `push origin HEAD`, and rebase+push.
- **Automatic Git upgrades ([`config/git/common.gitconfig`](config/git/common.gitconfig)):** `zdiff3` conflict markers, `histogram` diffs, `rerere` (auto-replays past conflict resolutions), `fsmonitor`, `pull.rebase = true`, `fetch.prune = true`, `push.autoSetupRemote = true`.

### 5. Ghostty & tmux (Local + Remote Linux/HPC)

- **Ghostty ([`config/ghostty/config`](config/ghostty/config)):** Catppuccin Mocha, `JetBrainsMono Nerd Font`, `Cmd + Shift + ,` live-reloads config, SSH automatically syncs Ghostty's terminfo to remote hosts (`ssh-env,ssh-terminfo`), and `Ctrl+Shift+D/E/W` / `Ctrl+Shift+H/J/K/L` manages native splits.
- **tmux ([`tmux/tmux.conf.symlink`](tmux/tmux.conf.symlink)):** Prefix `Ctrl+b`, `tmux-256color`, 24-bit RGB, `allow-passthrough on`:
  - **`Ctrl-h/j/k/l`** — move between tmux panes and Neovim splits (no prefix needed)
  - **`Prefix + -`** / **`Prefix + _`** (or `|`) — split horizontally / vertically in the current directory
  - **`Prefix + T`** — **`sesh`** fuzzy popup switching across tmux sessions & Zoxide directories (`^t` tmux, `^x` zoxide, `^g` configs, `^d` kill session)
  - **`Prefix + G`** — floating **Lazygit** popup in the current pane's directory
  - **`Prefix + /`** — floating scratch shell popup in the current pane's directory
  - **`Prefix + g`** — **`extrakto`** fuzzy grab paths/URLs/words from pane output
  - **`Prefix + S`** — toggle `synchronize-panes` (type into all panes at once)
  - **`Prefix + C-k`** — clear screen + scrollback; **`Prefix + r`** — reload config; **`Prefix + E`** — edit config
  - **`Prefix + Enter` → `v` → `y`** — copies straight to your macOS clipboard via **OSC 52** (works over SSH/HPC without `xclip`)
  - **`Prefix + Ctrl-s` / `Prefix + Ctrl-r`** — save/restore sessions via `tmux-resurrect` (`tmux-continuum` auto-saves every 15 min).

### 6. Toolchains, Utilities & Diagnostics

- **Mise ([`config/mise/config.toml`](config/mise/config.toml)):** `mise ls`, `mise upgrade`, `mise use node@22` — manages cross-platform CLI tools and runtimes (replaces `nvm`/`pyenv`/`rbenv`).
- **`conda` / `mamba`:** Lazy-loaded on first call (0 ms startup cost); `uv` and `pixi` ready for Python/Conda-forge projects.
- **Utilities:** `extract <archive>` (uses **`ouch`**), `sd <old> <new> <files>` (cleaner `sed`), `hyperfine '<cmd>'` (benchmarking), `btm` (system monitor), `duf` / `dust` / `ncdu` (disk usage), `tldr <cmd>` (concise examples), `clipcopy` / `clippaste` / `fmtjson` (formats clipboard JSON via `jq`), `pubkey` (copies `~/.ssh/id_ed25519.pub`), `tp <host> <port>` (SSH local tunnel).
- **Local/HPC LLMs ([`zsh/lclaude.zsh`](zsh/lclaude.zsh)):** `lclaude`, `glm53flash [node]`, `kimi31pro [node]`, `hglm53flash` (finds running Slurm job node via `squeue`) — pass extra args through and read private gateway IPs from gitignored `zsh/user-config.zsh.local`.
- **Diagnostics:** `shell-help [topic]` (or `?`), `shell-doctor`, and `script/doctor`.

---

## Private Config & SSH

Never commit tokens, private IPs, or hostnames:

- **Secrets & local env vars:** Copy `zsh/user-config.zsh.local.example` to `zsh/user-config.zsh.local` (gitignored).
- **SSH hosts, private IPs, `ProxyJump`, and `RemoteForward`:** Put them in `~/.ssh/config.local` (`chmod 600`), included by [`ssh/config.example`](ssh/config.example).

## Structure

- `atuin/`: self-hosted sync server template (`server.toml.example`)
- `bin/`: executables added to `$PATH`
- `config/`: XDG configs symlinked into `~/.config/`
- `homebrew/`: macOS `Brewfile` and `install.sh`
- `ssh/`: SSH `config.example` template
- `topic/*.zsh`: shell configuration loaded by Zsh
- `topic/*.symlink`: linked to `~/.$name`
- `script/setup`, `script/doctor`: installer and health check
