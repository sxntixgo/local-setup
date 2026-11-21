# ~/.zshrc - Clean, fast zsh configuration without oh-my-zsh

# =============================================================================
# History Configuration
# =============================================================================
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY          # Share history between sessions
setopt HIST_IGNORE_DUPS       # Don't record duplicates
setopt HIST_IGNORE_SPACE      # Don't record commands starting with space
setopt HIST_REDUCE_BLANKS     # Remove blank lines

# =============================================================================
# Key Bindings
# =============================================================================
bindkey -e                    # Emacs key bindings
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# =============================================================================
# Completion System
# =============================================================================
autoload -Uz compinit
# Only regenerate completion dump once a day for speed
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'  # Case insensitive

# =============================================================================
# PATH Configuration
# =============================================================================
export PATH="/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Homebrew (Apple Silicon)
if [[ -d "/opt/homebrew/bin" ]]; then
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
fi

# Go
export GOPATH="$HOME/go"
export PATH="$PATH:/usr/local/go/bin:$GOPATH/bin"

# Python
export PATH="$PATH:$HOME/Library/Python/3.12/bin"

# Flutter (uncomment if needed)
# export PATH="$PATH:$HOME/Documents/Dev/flutter/bin"

# Android SDK (uncomment if needed)
# export PATH="$PATH:$HOME/Library/Android/sdk/platform-tools"
# export PATH="$PATH:$HOME/Library/Android/sdk/emulator"

# MySQL client (uncomment if needed)
# export PATH="/usr/local/opt/mysql-client/bin:$PATH"

# =============================================================================
# Environment Variables
# =============================================================================
export EDITOR='vim'
export VISUAL='vim'
export LANG='en_US.UTF-8'
export LC_ALL='en_US.UTF-8'

# =============================================================================
# Aliases
# =============================================================================
# File listing
alias ls='ls -G'
alias ll='ls -lah'
alias la='ls -la'

# Grep with color
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Git shortcuts (from oh-my-zsh git plugin)
alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit -v'
alias gcm='git commit -m'
alias gco='git checkout'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git pull'
alias gp='git push'
alias gst='git status'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'

# bat (if installed)
#
# Skipped under Claude Code. Its Bash tool captures this file's aliases into a
# shell snapshot and replays them on every command, so aliasing `cat` to a
# syntax highlighter taxes every file read the agent does. Measured on a
# 58k-line file: cat ~4ms/call, bat --style=plain ~78ms/call (18x).
if [[ -z "${CLAUDECODE:-}" ]]; then
  if command -v bat &> /dev/null; then
    alias cat='bat --style=plain'
  elif command -v batcat &> /dev/null; then
    alias bat='batcat'
    alias cat='batcat --style=plain'
  fi
fi

# Claude Code
alias claude="$HOME/.local/bin/claude"

# =============================================================================
# GNU userland for Claude Code
# =============================================================================
# macOS ships BSD sed/awk/sort. Their flags differ from the GNU forms most
# snippets assume (`sed -i` needs an argument, no `\+`, no `sort --parallel`),
# which costs the agent a retry every time it guesses GNU syntax. Put the GNU
# builds first *only* for Claude Code, so the interactive shell keeps stock BSD
# behaviour and nothing you type by hand changes meaning.
if [[ -n "${CLAUDECODE:-}" ]]; then
  for _gnu in coreutils gnu-sed gawk findutils; do
    _gnubin="$(brew --prefix 2>/dev/null)/opt/${_gnu}/libexec/gnubin"
    [[ -d "$_gnubin" ]] && export PATH="$_gnubin:$PATH"
  done
  unset _gnu _gnubin
fi

# =============================================================================
# Plugins (loaded via Homebrew on macOS, apt on Linux)
# =============================================================================
# Interactive-only: line editing widgets and the prompt are pure UI, and
# sourcing them costs startup time in every non-interactive shell.
if [[ -o interactive ]]; then
  # macOS (Homebrew)
  if [[ -f "$(brew --prefix 2>/dev/null)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  # Linux (apt)
  elif [[ -f "/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  fi

  # =============================================================================
  # Starship Prompt
  # =============================================================================
  eval "$(starship init zsh)"
fi

# =============================================================================
# Colored man pages
# =============================================================================
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'
