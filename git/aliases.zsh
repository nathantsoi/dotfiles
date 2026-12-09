# Git aliases & helpers (uses git directly + delta via gitconfig).

alias ga='git add'
alias gl='git log'
alias glp='git log -p'
alias glog="git log --graph --pretty=format:'%Cred%h%Creset %an: %s - %Creset %C(yellow)%d%Creset %Cgreen(%cr)%Creset' --abbrev-commit --date=relative"
alias glg='git log --oneline --graph --all --decorate --abbrev-commit'
alias gdf='git log --name-only --oneline'
alias gpu='git push origin HEAD'
alias gd='git diff'
alias gdc='git diff --cached'
alias gc='git commit'
alias gco='git checkout'
alias gb='git branch'
alias gs='git status'
alias gss='git status -sb'
alias gp='git pull'
alias gpr='git pull --rebase'
alias git-sync='git pull --rebase && git push'
alias gt='git log --no-walk --tags --pretty="%h %d %s" --decorate=full'
alias gbl="git for-each-ref --sort=committerdate refs/heads/ --format='%(HEAD) %(color:yellow)%(refname:short)%(color:reset) - %(color:red)%(objectname:short)%(color:reset) - %(contents:subject) - %(authorname) (%(color:green)%(committerdate:relative)%(color:reset))'"
alias gsupdate='git submodule foreach git pull origin master'

ggall() {
  git grep "$1" $(git rev-list --all)
}

gdcol() {
  git diff "$1"
}

gdifff() {
  git diff-tree --no-commit-id --name-only "$1" -r
}

# Cross-platform trailing whitespace cleaner (macOS & Linux)
whitespace_cleaner() {
  if [[ -z "${1:-}" ]]; then
    print -u2 "Usage: whitespace_cleaner '*.py'"
    return 1
  fi
  if (( $+commands[sd] )); then
    find . -iname "$1" -type f -exec sd '[ \t]+$' '' {} +
  else
    find . -iname "$1" -type f -exec perl -pi -e 's/[ \t]+$//' {} +
  fi
}
