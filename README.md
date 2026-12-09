# Dotfiles

Modern cross-platform dotfiles for **macOS** and **Linux / no-root HPC clusters** featuring Ghostty, fast Zsh (< 80 ms startup), Antidote, Starship, Mise, Atuin, Zoxide, Neovim, tmux (OSC 52 + `sesh`), `delta`, `lazygit`, `yazi`, and `fzf`.

## Install

```sh
git clone git@github.com:nathantsoi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
sudo -v   # optional; omit on shared/no-root Linux servers
script/setup
script/doctor
```

### Install mode (sticky)

The first run records an **install mode** — `sudo` if sudo was available, or `user` if it wasn't — and reuses that mode on later runs:

```sh
DOTFILES_INSTALL_MODE=user script/setup   # force a no-root (re)install
DOTFILES_INSTALL_MODE=sudo script/setup   # force a sudo (re)install
rm "${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/install-mode"
```

- **macOS:** Uses `homebrew/Brewfile` (system packages, `ghostty`, `font-jetbrains-mono-nerd-font`, `miniforge`) + `config/mise/config.toml` for cross-platform CLI tools and runtimes.
- **Linux without sudo:** Skips `apt-get`, installs **Mise** user-locally (`~/.local/bin/mise`) to pull checksum-verified static binaries from the Aqua registry (`config/mise/config.toml`), installs Miniforge + conda-forge `zsh`, and adds a guarded `exec zsh` to `~/.bashrc` / `~/.bash_profile`.

## Modern Stack

- **Terminal Emulator:** [Ghostty](https://ghostty.org) (`config/ghostty/config`) — Catppuccin Mocha theme, `JetBrainsMono Nerd Font`, native SSH terminfo auto-sync (`ssh-env,ssh-terminfo`), OSC 52 clipboard.
- **Shell & Plugins:** Zsh + [Antidote](https://antidote.sh) (`fzf-tab`, `zsh-autosuggestions`, `fast-syntax-highlighting`) + single 24h-cached `compinit`.
- **Prompt:** [Starship](https://starship.rs) (`config/starship.toml`) with a Catppuccin Mocha Powerline theme, `$SLURM_JOB_ID`, Pixi/Conda/venv indicators, and a pure-Zsh fallback.
- **Runtimes & CLI Tools:** [Mise](https://mise.jdx.dev) (`config/mise/config.toml`) replacing `nvm`/`pyenv`/`rbenv` + `uv` + lazy-loaded `conda`/`mamba`.
- **History (Zsh only, zero cloud):** [Atuin](https://atuin.sh) (`config/atuin/config.toml`) stores Zsh history in a local SQLite DB (`auto_sync = false`, `update_check = false`, Bash never hooked). For free self-hosted master/client E2EE sync over Tailscale/LAN or SSH `RemoteForward`, see [`atuin/server.toml.example`](atuin/server.toml.example).
- **Multiplexer & Sessions:** `tmux` (`tmux/tmux.conf.symlink`) with `tmux-256color`, 24-bit RGB, OSC 52 clipboard over SSH, `allow-passthrough`, `vim-tmux-navigator` (`Ctrl-h/j/k/l`), `sesh` (`Prefix + T`), `lazygit` popup (`Prefix + G`), scratch shell (`Prefix + /`), and `extrakto` (`Prefix + g`).
- **Git & Diffs:** `config/git/common.gitconfig` (`delta`, `zdiff3`, `histogram`, `rerere`, `fsmonitor`, `pull.rebase`, `fetch.prune`) + `lazygit`.
- **Editor:** Lua [Neovim](https://neovim.io) (`config/nvim/`) with `lazy.nvim`, `catppuccin/nvim`, `fzf-lua`, `oil.nvim`, `treesitter`, `gitsigns`, `lualine`, `which-key`, LSP/Mason, and native OSC 52 clipboard — plus a lean zero-plugin `vim` fallback (`vim/vimrc.symlink`).

## Private Config, Secrets & SSH

Never commit tokens, private IPs, or hostnames:

- **Secrets & local env vars:** Copy `zsh/user-config.zsh.local.example` to `zsh/user-config.zsh.local` (gitignored).
- **SSH hosts, private IPs, `ProxyJump`, and port-knocking:** Put them in `~/.ssh/config.local` (`chmod 600`), included by `ssh/config.example`.

## Shell Help & Diagnostics

```sh
shell-help                 # overview (topics: intro, prompt, keys, navigation, search, git, tmux, tools, doctor)
shell-doctor               # interactive tool, prompt, and Atuin status check
script/doctor              # syntax, shellcheck, startup latency budget, and deferred report
```

## Structure

- `bin/`: executables added to `$PATH`
- `config/`: XDG configs symlinked into `~/.config/`
- `homebrew/`: macOS `Brewfile` and `install.sh`
- `ssh/`: SSH `config.example` template
- `topic/*.zsh`: shell configuration loaded by Zsh
- `topic/*.symlink`: linked to `~/.$name`
- `script/setup`, `script/doctor`: installer and health check
