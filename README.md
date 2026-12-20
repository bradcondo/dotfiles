# Dotfiles

My shell, tmux and Neovim configuration on macOS (Ghostty, zsh, Neovim 0.12).

| Path | Lives at |
|---|---|
| `.zshrc`, `.zprofile`, `.p10k.zsh` | `~/` |
| `.tmux.conf` | `~/` |
| `nvim/` | `~/.config/nvim/` |

`./sync.sh` copies the live files from `$HOME` into this repo.

API keys and tokens are not stored here. `.zshrc` sources `~/.zsh_secrets`, which stays on the machine.
