# Dotfiles

My shell, terminal, tmux and Neovim configuration on macOS.

| Path | Lives at | What |
|---|---|---|
| `.zshrc`, `.zprofile` | `~/` | zsh: plain config, no framework |
| `.zsh_plugins.txt` | `~/` | zsh plugins, loaded by antidote |
| `starship.toml` | `~/.config/` | prompt |
| `ghostty/config` | `~/Library/Application Support/com.mitchellh.ghostty/` | terminal |
| `.tmux.conf` | `~/` | tmux |
| `nvim/` | `~/.config/nvim/` | Neovim 0.12, lazy.nvim |

## Install on a new machine

```
brew install starship fzf zoxide eza antidote fd ripgrep bat neovim tmux tree-sitter-cli
```

Then copy the files to the locations above. `./sync.sh` goes the other way: it copies the live files from `$HOME` into this repo.

API keys and tokens are not stored here. `.zshrc` sources `~/.zsh_secrets`, which stays on the machine.

## Neovim keys added for Claude

| Key | Action |
|---|---|
| `<leader>cc` | Toggle Claude Code split |
| `<leader>cf` | Focus Claude |
| `<leader>cr` / `<leader>cC` | Resume a session / continue the last one |
| `<leader>cb` | Add current buffer to Claude's context |
| `<leader>cs` (visual) | Send selection to Claude |
| `<leader>cy` / `<leader>cn` | Accept / reject Claude's diff |
| `<leader>cq` | Quick question popup (includes the visual selection) |
