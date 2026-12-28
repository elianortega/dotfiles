export ZSH="$HOME/.oh-my-zsh"

# ----------------------
# Homebrew (Apple Silicon)
# ----------------------
eval "$(/opt/homebrew/bin/brew shellenv)"

# ----------------------
# Add Scripts to path
# ----------------------
export PATH="$HOME/.local/bin:$PATH:$HOME/.local/scripts"

# ----------------------
# TMUX NVIM ALIASES
# ----------------------
alias n="nvim"
alias c="cursor"

# ----------------------
# Eza better ls
# ----------------------
alias ls="eza --icons=always"


# ----------------------
# Zoxide better cd
# ----------------------
eval "$(zoxide init zsh)"
# alias cd="z"
# alias cdd="cd"


# ----------------------
# Git Aliases
# ----------------------
alias gitclean="git for-each-ref --format '%(refname:short)' refs/heads | grep -v \"master\\|main\\|develop\" | xargs git branch -D"
alias cz="cz commit"
alias lg="lazygit"
alias gco="git checkout" 
alias gcb="git checkout -b" 
alias gaa="git add --all" 
alias gl="git pull"
alias gp="git push"
alias ..="cd .."

# ----------------------
# Flutter Aliases
# ----------------------
alias flutter="fvm flutter"
alias dart="fvm dart"
alias pg="flutter pub get"
alias fcpg="flutter clean && flutter pub get"
alias vpg="very_good packages get -r"
alias vgt='very_good test -j 4 --optimization --coverage --exclude-coverage "lib/generated/**" --test-randomize-ordering-seed random'
alias fbr="flutter pub run build_runner build --delete-conflicting-outputs"

alias oapk="open build/app/outputs/flutter-apk"
alias oappbundle="open build/app/outputs/bundle"
alias oipa="open build/ios/ipa"
alias f10n="flutter gen-l10n"

# ----------------------
# Export Flutter
# ----------------------
export FLUTTER_HOME=~/fvm/default
PATH=$FLUTTER_HOME/bin:$PATH

# export DART_HOME=~/fvm/default/bin/cache/dart-sdk
# PATH=$PATH:$DART_HOME/bin:$PATH
PATH=$PATH:~/.pub-cache/bin:$PATH

# ----------------------
# Flutter NVIM
# ----------------------
# I want to use $@ for all arguments but they don't contain space for me
# I want to use $@ for all arguments but they don't contain space for me
function fw(){
  tmux send-keys "flutter run $1 $2 $3 $4 $5 $6 $7 $8 --pid-file=/tmp/tf1.pid" Enter \;\
  split-window -v \;\
  send-keys 'npx -y nodemon -e dart -x "cat /tmp/tf1.pid | xargs kill -s USR1"' Enter \;\
  resize-pane -y 5 -t 1 \;\
  select-pane -t 0 \;
}

# ----------------------
# Flutter Android
# ----------------------
export ANDROID_HOME=~/Library/Android/sdk
PATH=$PATH:$ANDROID_HOME/build-tools
PATH=$PATH:$ANDROID_HOME/platform-tools
PATH=$PATH:$ANDROID_HOME/tools
PATH=$PATH:$ANDROID_HOME/tools/bin/


# ----------------------
# NVM Installation
# ----------------------
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# ----------------------
# OpenJDK Installation
# ----------------------
PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
CPPFLAGS="-I/opt/homebrew/opt/openjdk/include"

# ----------------------
# Ruby - Need to make sure that use the Homebrew Ruby, not the system one
# Very Good Flutter Setup
# ----------------------
export PATH="/usr/local/opt/ruby/bin:$PATH"


# ----------------------
# Autossugestions
# ----------------------
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ----------------------
# History setup
# ----------------------
HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

# ----------------------
# Completion with arrows based on history
# ----------------------
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ----------------------
# Protocol Buffers
# ----------------------
export PATH="/opt/homebrew/opt/protobuf@3/bin:$PATH"

# ----------------------
# RUST
# ----------------------
export PATH="/opt/homebrew/opt/rustup/bin:$PATH"

# ----------------------
# OH MY ZSH
# ----------------------
plugins=(git)
source $ZSH/oh-my-zsh.sh
unalias gsd 2>/dev/null

# ----------------------
# Starship Prompt
# ----------------------
eval "$(starship init zsh)"

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /Users/elianortega/.dart-cli-completion/zsh-config.zsh ]] && . /Users/elianortega/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]

export PATH="/Users/elianortega/.shorebird/bin:$PATH"

# ----------------------
# VPN (Surfshark WireGuard + Tailscale)
# ----------------------
alias vpn="$HOME/dotfiles/.dotfiles-personal/vpn/vpn"

# Work Aliases

# Somnio work account. Separate config dir means a separate Keychain entry
# (Claude Code-credentials-<sha256 of this path>), so both accounts stay logged
# in at once. Tooling is symlinked from ~/.claude; auth/history/projects are not.
alias claudew='CLAUDE_CONFIG_DIR="$HOME/.claude-work" claude'

# Start Claude Code with claude.ai connectors for this session only.
# They are off by default (ENABLE_CLAUDEAI_MCP_SERVERS=false in settings.json).
#   claude-with apify            only Apify
#   claude-with apify drive      several
#   claude-with all              every connector
# Anything after the names is passed to claude.
claude-with() {
  local -A names=(
    apify "claude.ai Apify" gmail "claude.ai Gmail" drive "claude.ai Google Drive"
    calendar "claude.ai Google Calendar" slack "claude.ai Slack"
    atlassian "claude.ai Atlassian Rovo" higgsfield "claude.ai Higgsfield"
    canva "claude.ai Canva" wallet "claude.ai Wallet App" docs "claude.ai Claude Docs"
  )
  local -a want=() denied=()
  local all=0 k
  while (( $# )) && [[ $1 != -* ]]; do
    if [[ $1 == all ]]; then all=1
    elif (( ${+names[$1]} )); then want+=($1)
    else break; fi
    shift
  done
  if (( !all && !${#want} )); then
    print "usage: claude-with <all|${(kj:|:)names}>... [claude args]"; return 1
  fi
  if (( !all )); then
    for k in ${(k)names}; do
      (( ${want[(Ie)$k]} )) || denied+=("{\"serverName\":\"${names[$k]}\"}")
    done
  fi
  claude --settings "{\"env\":{\"ENABLE_CLAUDEAI_MCP_SERVERS\":\"true\"},\"deniedMcpServers\":[${(j:,:)denied}]}" "$@"
}

# Rust
export PATH="$HOME/.cargo/bin:$PATH"

# shipmate credential vault (set up once, reused by every shipmate project)
[ -f ~/.shipmate/secrets/env.sh ] && source ~/.shipmate/secrets/env.sh

# direnv: per-folder environment (.envrc), e.g. a project-scoped Supabase token.
# Kept last so it wraps every prompt hook added above.
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
