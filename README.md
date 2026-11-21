# local-setup

Personal dev environment config for running Claude Code in a VS Code dev container.

## What's included

| Directory | Config |
|-----------|--------|
| `.devcontainer/` | devcontainer.json + embedded configs copied into the container at setup |
| `claude-code/` | Status line, keybindings, settings, tool-preference CLAUDE.md |
| `ghostty/` | Terminal config |
| `iterm2/` | Color profile |
| `starship/` | Prompt config |
| `vim/` | Plugin-free .vimrc with custom statusline |
| `vscode/` | Settings + keybindings |
| `zsh/` | Shell config (no oh-my-zsh) |

## Stack

- **Container:** Ubuntu 24.04 (base image) + `gh` and Claude Code installed via `postCreateCommand`. Runs natively on arm64 (Apple Silicon) and x86_64: `setup.sh` picks each tool's release build and SHA256 pin for the container's architecture
- **Theme:** Catppuccin Mocha everywhere
- **Font:** JetBrains Mono Nerd Font
- **Shell:** Zsh + Starship prompt
- **Editor:** Vim (in container), VS Code (host)
- **CLI:** Claude Code (standalone installer)

## Usage

The dev container expects a sibling folder layout on your machine:

```
~/Documents/Dev/claude-container/
├── .devcontainer/          # copy of this repo's .devcontainer/
└── repositories/           # your working repos (bind-mounted into the container)
```

1. Create `~/Documents/Dev/claude-container/repositories/`
2. Copy `.devcontainer/` from this repo into `~/Documents/Dev/claude-container/.devcontainer/`
3. Open `~/Documents/Dev/claude-container` in VS Code
4. Reopen in Container (Cmd+Shift+P > "Dev Containers: Reopen in Container")

The container opens to `/workspaces/repositories`, which is bind-mounted from `~/Documents/Dev/claude-container/repositories` so your clones persist across container rebuilds.

For applying the host-side configs (iTerm2, Ghostty, VS Code, etc.) on a fresh Mac, see [INSTALL.md](INSTALL.md).

## Notes

- Copilot is uninstalled (see `INSTALL.md`)
- Shift+Enter for newlines in Claude Code is pre-configured via `keybindings.json`
- VS Code layout is file explorer | editor: no editor tab bar, no bottom panel. Terminals open as editor tabs and start in `$HOME`
- VS Code chords: `home home` opens a new terminal in the editor area, `pageup pageup` hides/shows the file explorer
- The Claude Code status line is two lines: metrics on the first (5h and 7d usage windows with time to reset, context, tokens), conversation id and Remote Control state on the second
- Configs are duplicated in `.devcontainer/configs/` so the container is self-contained and doesn't need to reference paths outside `${localWorkspaceFolder}`
- `.zshrc` serves two callers: your terminal, and Claude Code's Bash tool (which snapshots this file's aliases and replays them on every command). Human-facing aliases are gated behind `$CLAUDECODE` so the agent gets plain `cat` rather than `bat`, and GNU `sed`/`awk`/`sort` rather than the BSD builds
- `claude-code/CLAUDE.md` tells Claude which tool to reach for. Claude Code already ships ripgrep (the `Grep` tool), and shadows Bash `grep`/`find` with ugrep/bfs, so that file covers the tools it does *not* ship: `ast-grep`, `uv`, `duckdb`, `sd`
