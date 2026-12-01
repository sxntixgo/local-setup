# Installation Guide

Instructions for applying each config on the Mac (e.g., a fresh install).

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

## Yazi

```bash
brew install yazi
mkdir -p ~/.config/yazi
cp yazi/theme.toml yazi/init.lua yazi/yazi.toml yazi/package.toml ~/.config/yazi/
ya pkg install   # fetches the plugins pinned in package.toml (starship, git)
```

The header bar shows the first line of your Starship prompt, so Starship must be installed first.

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

# Catppuccin Mocha color theme and file icons (settings.json selects both)
code --install-extension Catppuccin.catppuccin-vsc
code --install-extension Catppuccin.catppuccin-vsc-icons

# Dev Containers
code --install-extension ms-vscode-remote.remote-containers
```

With no editor tab bar, switch between open files and terminals from the
**Open Editors** view. It's hidden by default and lives in VS Code's UI state,
not `settings.json`: right-click the **EXPLORER** header and tick **Open Editors**.

## Vim

```bash
cp vim/.vimrc ~/.vimrc
```

Requires a terminal with true color support and a Nerd Font installed.

## Fast CLI tools

Claude Code prefers these over the BSD userland macOS ships. See
`claude-code/CLAUDE.md` for what gets used when.

```bash
# Structural search, Python runner, tabular queries
brew install ast-grep uv duckdb

# GNU userland — .zshrc puts these ahead of BSD only when Claude Code is running
brew install coreutils gnu-sed gawk findutils

# Text/file utilities
brew install sd fd hyperfine tokei jq
```

`ripgrep` is not in the list on purpose: Claude Code embeds its own copy and
invokes it directly, and also shadows Bash `grep` with ugrep and `find` with
bfs. Installing `rg` yourself is only useful for your own interactive use.

## Claude Code

```bash
# Install Claude Code (standalone)
curl -fsSL https://claude.ai/install.sh | bash

# Copy config files
mkdir -p ~/.claude
cp claude-code/settings.json ~/.claude/settings.json
cp claude-code/statusline.sh ~/.claude/statusline.sh
cp claude-code/keybindings.json ~/.claude/keybindings.json
cp claude-code/CLAUDE.md ~/.claude/CLAUDE.md
```

Run `/terminal-setup` inside Claude Code if Shift+Enter doesn't work in your terminal.

Verify the search backend with `claude doctor` — it prints
`Search: OK (bundled)` when the embedded ripgrep is healthy.

## Dev Containers

See the `devcontainer` repo (`~/Dev/devcontainer`) and `homestack` (`bin/dev`, `.devcontainer/`).
