# Ensure dotfiles bin/ and standard local bin dirs are on PATH (never relative ./bin).
path_prepend_if_exists "$ZSH/bin"
path_prepend_if_exists "$HOME/.local/bin"
