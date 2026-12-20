# ~/.zshrc

# ---------------------------------------------------------------- History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history share_history hist_verify
setopt hist_ignore_dups hist_ignore_space hist_expire_dups_first

# ---------------------------------------------------------------- Options
setopt auto_cd auto_pushd pushd_ignore_dups pushd_minus
setopt interactive_comments long_list_jobs complete_in_word always_to_end
unsetopt flow_control

# ---------------------------------------------------------------- Keys
bindkey -e                                    # emacs keys, even with EDITOR=nvim
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search    # Up: history matching what's typed
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word                # Ctrl-Right
bindkey '^[[1;5D' backward-word               # Ctrl-Left
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[Z' reverse-menu-complete          # Shift-Tab
bindkey '^X^E' edit-command-line              # Ctrl-X Ctrl-E: edit command in nvim

# ---------------------------------------------------------------- Environment
export EDITOR=nvim
export VISUAL=nvim
export ERL_AFLAGS="-kernel shell_history enabled"   # history in iex
export HOMEBREW_NO_AUTO_UPDATE=1
export BAT_THEME="1337"

# asdf
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

# Fly
export FLYCTL_INSTALL="$HOME/.fly"
export PATH="$FLYCTL_INSTALL/bin:$PATH"

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/Users/brad/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/Users/brad/miniconda3/etc/profile.d/conda.sh" ]; then
        . "/Users/brad/miniconda3/etc/profile.d/conda.sh"
    else
        export PATH="/Users/brad/miniconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# JDK and Android SDK for React Native
export JAVA_HOME="/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home"
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools"

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"

# Private keys and tokens live outside this file
[[ -f ~/.zsh_secrets ]] && source ~/.zsh_secrets

# ---------------------------------------------------------------- Completion
autoload -Uz compinit
[[ -d ~/.cache/zsh ]] || mkdir -p ~/.cache/zsh
if [[ -n ~/.cache/zsh/zcompdump(#qN.mh+24) ]]; then
  compinit -d ~/.cache/zsh/zcompdump          # full rebuild once a day
else
  compinit -C -d ~/.cache/zsh/zcompdump
fi
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no                # fzf-tab draws the menu
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons $realpath'
zstyle ':fzf-tab:complete:z:*' fzf-preview 'eza -1 --color=always --icons $realpath'

[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# ---------------------------------------------------------------- Plugins
# Listed in ~/.zsh_plugins.txt
source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh
antidote load

# ---------------------------------------------------------------- Tools
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
source <(fzf --zsh)                           # Ctrl-R history, Ctrl-T files, Alt-C cd
eval "$(zoxide init zsh)"                     # z <dir>, zi for a picker

# ---------------------------------------------------------------- Aliases
alias zshrc="nvim ~/.zshrc"
alias src="source ~/.zshrc"
alias vim="nvim"
alias nvc="nvim ~/.config/nvim"
alias df="nvim ~/Code/dotfiles"
alias ssl="local-ssl-proxy --key ~/Code/hooplocal.dev-key.pem --cert ~/Code/hooplocal.dev.pem --source 443 --target"

alias ls="eza --icons --group-directories-first"
alias l="eza -lah --icons --group-directories-first --git"
alias ll="eza -lh --icons --group-directories-first --git"
alias la="eza -lah --icons --group-directories-first --git"
alias lt="eza --tree --level=2 --icons --group-directories-first"
alias ...="cd ../.."
alias ....="cd ../../.."

# ---------------------------------------------------------------- Functions
# tsnew <name>: new TypeScript console project with Prettier, ESLint and Vitest
tsnew() {
  [[ -n $1 ]] || { echo "usage: tsnew <name>" >&2; return 1; }
  mkdir -p "$1" && cd "$1" || return
  npm init -y >/dev/null
  npm pkg set type=module \
    scripts.start="node --experimental-strip-types --no-warnings main.ts" \
    scripts.dev="node --experimental-strip-types --no-warnings --watch main.ts" \
    scripts.check="tsc" \
    scripts.lint="eslint ." \
    scripts.format="prettier --write ." \
    scripts.test="vitest run" \
    scripts.test:watch="vitest"
  # typescript-eslint supports TypeScript below 6.1, so stay on 6.0.x
  npm install --save-dev --silent "typescript@~6.0" @types/node \
    prettier eslint @eslint/js typescript-eslint eslint-config-prettier vitest || return
  cat > tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "es2022",
    "module": "nodenext",
    "strict": true,
    "noEmit": true,
    "allowImportingTsExtensions": true,
    "erasableSyntaxOnly": true,
    "types": ["node"]
  }
}
EOF
  cat > eslint.config.js <<'EOF'
import eslint from "@eslint/js";
import { defineConfig } from "eslint/config";
import tseslint from "typescript-eslint";
import prettier from "eslint-config-prettier";

export default defineConfig(
  { ignores: ["node_modules", "dist", "coverage"] },
  eslint.configs.recommended,
  tseslint.configs.recommended,
  prettier, // turns off lint rules that would fight Prettier
);
EOF
  echo '{ "printWidth": 100 }' > .prettierrc   # Prettier's defaults, with longer lines than its 80
  printf 'node_modules\ndist\ncoverage\n' > .gitignore
  printf 'node_modules\ndist\ncoverage\npackage-lock.json\n' > .prettierignore
  if [[ ! -e main.ts ]]; then
    cat > main.ts <<'EOF'
export function greet(name: string): string {
  return `hello, ${name}`;
}

console.log(greet("world"));
EOF
    cat > main.test.ts <<'EOF'
import { expect, test } from "vitest";
import { greet } from "./main.ts";

test("greet", () => {
  expect(greet("brad")).toBe("hello, brad");
});
EOF
  fi
  npm start
}

# ---------------------------------------------------------------- Prompt
# Configured in ~/.config/starship.toml
eval "$(starship init zsh)"

# Collapse finished prompts to a single "❯" line so scrollback stays compact.
zle-line-init() {
  emulate -L zsh
  [[ $CONTEXT == start ]] || return 0
  while true; do
    zle .recursive-edit
    local -i ret=$?
    [[ $ret == 0 && $KEYS == $'\4' ]] || break
    [[ -o ignore_eof ]] || exit 0
  done
  local saved_prompt=$PROMPT saved_rprompt=$RPROMPT
  PROMPT='%F{green}❯%f ' RPROMPT=''
  zle .reset-prompt
  PROMPT=$saved_prompt RPROMPT=$saved_rprompt
  if (( ret )); then zle .send-break; else zle .accept-line; fi
  return ret
}
zle -N zle-line-init
