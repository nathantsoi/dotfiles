# tmux

The config is [Oh my tmux!](https://github.com/gpakosz/.tmux) with local changes. It has two add-ons:

- **vim-tmux-navigator** lets you move between tmux panes and vim splits with the same keys.
- **extrakto** lets you pick paths, URLs and IDs off the screen without using copy mode.

| File | What it is |
| --- | --- |
| `tmux.conf.symlink` → `~/.tmux.conf` | Main config, including the navigator key bindings and the extrakto loader at the bottom |
| `tmux.conf.local.symlink` → `~/.tmux.conf.local` | Oh my tmux theme and options |
| `tmux.conf.{linux,osx,cygwin}.symlink` | Per-OS settings |
| `install.sh` | Installs tmux and clones extrakto into `~/.tmux/plugins/extrakto` |
| `../vim/vimrc.symlink` | Contains `Plug 'christoomey/vim-tmux-navigator'`, the vim half of the navigator |

After changing the config, reload it with `tmux source-file ~/.tmux.conf`. In vim, run `:PlugInstall` once to get the navigator plugin.

## Daily keys

The prefix is `C-b`. In this README, `prefix x` means press `C-b`, let go, then press `x`.

| Keys | Action |
| --- | --- |
| `prefix -` / `prefix _` | Split into top/bottom / left/right |
| **`C-h` `C-j` `C-k` `C-l`** | Move left/down/up/right, between tmux panes and vim splits alike |
| `C-l` with no pane to the right | Clear the screen and scrollback |
| `prefix +` | Zoom the pane to full window and back |
| `prefix C-h` / `prefix C-l` | Previous / next window (repeatable) |
| `prefix Tab` | Last window |
| **`prefix g`** | extrakto: pick text from the pane |
| `prefix Enter` | Copy mode (vi keys; `v` selects, `y` copies) |
| `prefix e` | Toggle typing into every pane at once |
| `prefix m` | Toggle the mouse (on by default) |

## vim-tmux-navigator

`C-h/j/k/l` treats vim splits and tmux panes as one grid. In a vim split, the key moves between splits until there are none left in that direction, then crosses into the next tmux pane. In a shell pane, it moves between tmux panes. You no longer need to work out which layer you're in.

How it works: tmux checks whether the pane is running vim or fzf (the `is_vim` line in `tmux.conf.symlink`). If it is, tmux passes the key through and the vim plugin decides. If not, tmux moves the pane itself. In copy mode the same keys also move between panes.

**What you give up in a plain shell:** zsh's `C-k` (delete to end of line), `C-j` (Enter) and `C-h` (Backspace). Inside vim and fzf they still behave normally. If you need the real key in a shell, send it through tmux: `prefix` then `:send-keys C-k`.

**`C-l`** moves right when there's a pane to the right. Otherwise it clears the screen and scrollback, as before. For a guaranteed clear, run `clear` or move to the rightmost pane first.

### How to learn it

1. Open a window with `prefix _`, run `vim` in one pane, and `:vsplit` inside vim. You now have three columns.
2. Press `C-l` and `C-h` back and forth across all three until you stop thinking about which one is vim.
3. Once that feels natural, stop using `prefix` + arrow keys to change panes.

If `C-h` gets stuck inside vim, the vim plugin isn't loaded. Run `:PlugInstall` and restart vim.

## extrakto

Press `prefix g` and a popup lists every path, URL, word or line visible in the pane, plus some scrollback. Type to fuzzy-filter, then:

| Key (in the popup) | Action |
| --- | --- |
| `Enter` | Copy to the clipboard |
| `Tab` | Type it at the cursor in the pane |
| `C-f` | Cycle filters: word → all (words plus paths/URLs) → line |
| `C-g` | Grab more scrollback |
| `C-o` | Open it (URL in browser, file with the default app) |
| `C-e` | Open it in `$EDITOR` |
| `C-l` | Help |

### Where it helps

- **Job IDs:** after `squeue` or `sbatch`, use `prefix g`, type part of the ID, then `Tab` to put it after `scancel ` or `sacct -j `.
- **Paths from errors:** a compiler or Python traceback prints `foo/bar.py:123`. Pick it and press `C-e` to open it.
- **URLs:** pick a URL from logs or `git push` output and press `C-o`.
- **Hashes:** after `git log --oneline`, pick a hash and `Tab` it into `git show `.

### How to learn it

Next time you reach for the mouse or copy mode to grab something on screen, press `prefix g` instead. Start with `Tab`, since inserting at the cursor is the case that saves the most time. Pick up `C-f` once you need a whole line rather than a word.

## Install on a new machine

`script/setup` runs `tmux/install.sh`, which clones extrakto. If extrakto is missing, `tmux.conf` skips it without errors. To do it by hand:

```sh
git clone --depth 1 https://github.com/laktak/extrakto ~/.tmux/plugins/extrakto
vim +PlugInstall +qa
tmux source-file ~/.tmux.conf
```

extrakto needs `python3` and `fzf` on tmux's `PATH`. The popup needs tmux 3.2 or later.
