# local-setup

Personal config for the **macOS host** (puck): terminal, shell, prompt, editors, Claude Code.

The devcontainer setup moved to the private `devcontainer` repo (2026-11-20); containers mount it
read-only from `~/Dev/devcontainer`.

## What's included

| Directory | Config |
|-----------|--------|
| `claude-code/` | Status line, keybindings, settings, tool-preference CLAUDE.md |
| `ghostty/` | Terminal config |
| `iterm2/` | Color profile |
| `starship/` | Prompt config |
| `vim/` | Plugin-free .vimrc with custom statusline |
| `vscode/` | Settings + keybindings |
| `yazi/` | File manager: Catppuccin theme styled like the Starship prompt, starship + git plugins |
| `zsh/` | Shell config (no oh-my-zsh) |

## Stack

- **Theme:** Catppuccin Mocha everywhere
- **Font:** JetBrains Mono Nerd Font
- **Shell:** Zsh + Starship prompt
- **Editor:** VS Code; Vim in terminals
- **CLI:** Claude Code (standalone installer)

## Usage

On a fresh Mac, apply each config as described in [INSTALL.md](INSTALL.md).

`zsh/`, `starship/`, `vim/` and `claude-code/` have twins in `devcontainer/configs/` (identical on
2026-11-20). Change both when a setting should apply on the host and in containers.

## Notes

- Copilot is uninstalled (see `INSTALL.md`)
- Shift+Enter for newlines in Claude Code is pre-configured via `keybindings.json`
- VS Code layout is file explorer | editor: no editor tab bar, no bottom panel. Terminals open as editor tabs and start in `$HOME`
- VS Code chords: `home home` opens a new terminal in the editor area, `pageup pageup` hides/shows the file explorer
- The Claude Code status line is two lines: metrics on the first (5h and 7d usage windows with time to reset, context, tokens), conversation id and Remote Control state on the second
- `.zshrc` serves two callers: your terminal, and Claude Code's Bash tool (which snapshots this file's aliases and replays them on every command). Human-facing aliases are gated behind `$CLAUDECODE` so the agent gets plain `cat` rather than `bat`, and GNU `sed`/`awk`/`sort` rather than the BSD builds
- `claude-code/CLAUDE.md` tells Claude which tool to reach for. Claude Code already ships ripgrep (the `Grep` tool), and shadows Bash `grep`/`find` with ugrep/bfs, so that file covers the tools it does *not* ship: `ast-grep`, `uv`, `duckdb`, `sd`
