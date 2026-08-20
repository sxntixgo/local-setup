# Installation Guide

Instructions for applying each config outside the dev container (e.g., on a fresh Mac).

## Font

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

Required by Ghostty, iTerm2, VS Code, and Vim configs.

## Zsh

```bash
cp zsh/.zshrc ~/.zshrc
source ~/.zshrc
```

Requires zsh plugins installed via Homebrew:

```bash
brew install zsh-autosuggestions zsh-syntax-highlighting
```

## Starship

```bash
brew install starship
mkdir -p ~/.config
cp starship/starship.toml ~/.config/starship.toml
```

## Ghostty

```bash
mkdir -p ~/.config/ghostty
cp ghostty/config ~/.config/ghostty/config
```

## iTerm2

1. Open iTerm2 > Settings > Profiles
2. Click "Other Actions" > "Import JSON Profiles"
3. Select `iterm2/catppuccin-mocha.json`
4. Click "Other Actions" > "Set as Default"

## VS Code

```bash
# macOS paths
cp vscode/settings.json "$HOME/Library/Application Support/Code/User/settings.json"
cp vscode/keybindings.json "$HOME/Library/Application Support/Code/User/keybindings.json"

# Uninstall Copilot (shipped as built-in in recent VS Code versions, so --force is required)
code --uninstall-extension GitHub.copilot --force
code --uninstall-extension GitHub.copilot-chat --force
```

## Vim

```bash
cp vim/.vimrc ~/.vimrc
```

Requires a terminal with true color support and a Nerd Font installed.

## Claude Code

```bash
# Install Claude Code (standalone)
curl -fsSL https://claude.ai/install.sh | bash

# Copy config files
mkdir -p ~/.claude
cp claude-code/settings.json ~/.claude/settings.json
cp claude-code/statusline.sh ~/.claude/statusline.sh
cp claude-code/keybindings.json ~/.claude/keybindings.json
```

Run `/terminal-setup` inside Claude Code if Shift+Enter doesn't work in your terminal.

## Dev Container

No manual install needed. Open the repo in VS Code and select "Reopen in Container".
