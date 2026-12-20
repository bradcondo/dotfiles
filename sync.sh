#!/bin/bash
# Copy the live config from $HOME into this repo. Refuses to continue if a
# value from ~/.zsh_secrets shows up in any copied file.
set -euo pipefail
cd "$(dirname "$0")"

cp ~/.zshrc ~/.zprofile ~/.zsh_plugins.txt ~/.tmux.conf .
cp ~/.config/starship.toml starship.toml
mkdir -p ghostty && cp "$HOME/Library/Application Support/com.mitchellh.ghostty/config" ghostty/config
rm -rf nvim && cp -R ~/.config/nvim nvim
find . -name .DS_Store -delete

if [[ -f ~/.zsh_secrets ]]; then
  while IFS= read -r value; do
    [[ ${#value} -ge 8 ]] || continue
    if grep -rqF --exclude-dir=.git -- "$value" .; then
      echo "A secret from ~/.zsh_secrets is in the copied files. Not safe to commit." >&2
      exit 1
    fi
  done < <(sed -nE 's/^(# *)?export [A-Z_]+=["'\'']?([^"'\'']+)["'\'']?$/\2/p' ~/.zsh_secrets)
fi
echo "Synced. Review with: git status && git diff"
