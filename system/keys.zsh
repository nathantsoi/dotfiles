# Copy SSH public key (preferring ed25519 over RSA) to clipboard.
pubkey() {
  local key=""
  for candidate in "$HOME/.ssh/id_ed25519.pub" "$HOME/.ssh/id_rsa.pub"; do
    if [[ -r "$candidate" ]]; then
      key="$candidate"
      break
    fi
  done

  if [[ -z "$key" ]]; then
    print -u2 "pubkey: no ~/.ssh/id_ed25519.pub or ~/.ssh/id_rsa.pub found"
    return 1
  fi

  if (( $+commands[pbcopy] )); then
    pbcopy < "$key"
  elif (( $+commands[wl-copy] )); then
    wl-copy < "$key"
  elif (( $+commands[xclip] )); then
    xclip -selection clipboard < "$key"
  elif (( $+commands[xsel] )); then
    xsel --clipboard --input < "$key"
  else
    command cat "$key"
    return 0
  fi

  print -r -- "=> Copied ${key} to clipboard."
}
