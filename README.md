# local-setup

Personal dev environment config for running Claude Code in a VS Code dev container.

## What's included

| Directory | Config |
|-----------|--------|
| `.devcontainer/` | Dockerfile (Ubuntu 24.04) + devcontainer.json |
| `claude-code/` | Status line, keybindings, settings |
| `ghostty/` | Terminal config |
| `iterm2/` | Color profile |
| `starship/` | Prompt config |
| `vim/` | Plugin-free .vimrc with custom statusline |
| `vscode/` | Settings + keybindings |
| `zsh/` | Shell config (no oh-my-zsh) |

## Stack

- **Container:** Ubuntu 24.04 with Node.js 22, Python 3.12, Go 1.22
- **Theme:** Catppuccin Mocha everywhere
- **Font:** JetBrains Mono Nerd Font
- **Shell:** Zsh + Starship prompt
- **Editor:** Vim (in container), VS Code (host)
- **CLI:** Claude Code (standalone installer)

## Usage

1. Clone the repo
2. Open in VS Code
3. Reopen in Container (Cmd+Shift+P > "Dev Containers: Reopen in Container")

The container mounts `~/Documents/Dev/container-work` to `/workspace`.

## Notes

- Copilot is disabled globally
- Image paste in the container terminal is handled by the `terminal-paste-image` extension
- Shift+Enter for newlines in Claude Code is pre-configured via `keybindings.json`
