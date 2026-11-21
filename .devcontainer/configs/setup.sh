#!/usr/bin/env bash
# Provisioning script for the Claude Code devcontainer.
# Invoked by postCreateCommand. Pins versions and verifies SHA256 checksums
# for any binary fetched at container build time so a hijacked release or
# in-flight tampering cannot silently install a different binary.

set -euo pipefail

STARSHIP_VERSION="v1.25.1"
NERDFONT_VERSION="v3.1.1"
NERDFONT_SHA256="92225abcacf2fe500c59c5f16962528909a0c5caec8e2aa14a6546ff268a1db9"

# Fast CLI tools Claude Code prefers (see claude-code/CLAUDE.md).
ASTGREP_VERSION="0.45.1"
UV_VERSION="0.12.5"
DUCKDB_VERSION="v1.5.5"

# Release assets and pins differ per CPU architecture: the container matches
# the host, so Apple Silicon Macs get aarch64 and Intel hosts get x86_64.
#
# uv and starship publish a .sha256 alongside each archive and the aarch64
# pins were verified against it. ast-grep and duckdb publish no checksum
# manifest, so their pins were computed from a TLS-trusted download — the same
# trust level as the nerd-font pin above. Recompute with `sha256sum` when
# bumping.
case "$(uname -m)" in
  x86_64)
    STARSHIP_TARGET="x86_64-unknown-linux-gnu"
    STARSHIP_SHA256="4488c11ca632327d1f1f16fb2f102c0646094c35479cd5435991385da43c61ac"
    RUST_TARGET="x86_64-unknown-linux-gnu"
    ASTGREP_SHA256="76fb6555be6734fb5057dba8d2fb756430f374bb9e1af694cf1ce00e13238d63"
    UV_SHA256="68a509da24b06b4223a1c0175fb5eb5bc79342b76cbeff0cfe51ac3f5b17b6b2"
    DUCKDB_ARCH="amd64"
    DUCKDB_SHA256="08c0ca117111fcede14239d0093792352befdc174218c344d232c13279643d05"
    ;;
  aarch64 | arm64)
    # starship ships no aarch64 glibc build; the static musl build runs anywhere.
    STARSHIP_TARGET="aarch64-unknown-linux-musl"
    STARSHIP_SHA256="01517aab398959ea9ea73bdb4f032ea4dbb51dff5c8e5eb05b4a1b9b7ab872b8"
    RUST_TARGET="aarch64-unknown-linux-gnu"
    ASTGREP_SHA256="9ee7ec49aada3dc05135d21977af089a33fc3154ada25bab102daca90b5098f2"
    UV_SHA256="9bf43b4d1a07665bf64d4c4e710930b382321a785e0eb10aac07f46471f86a31"
    DUCKDB_ARCH="arm64"
    DUCKDB_SHA256="02163197027a42149147364d31fa67cac82108517a4be43304a1cc226eaef07a"
    ;;
  *)
    echo "ERROR: unsupported architecture '$(uname -m)'" >&2
    exit 1
    ;;
esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Claude Code installer. Upstream publishes no separate checksum; trust is TLS
# to claude.ai. Bump or replace with a pinned installer if Anthropic ships one.
curl -fsSL https://claude.ai/install.sh | bash

sudo apt-get update
sudo apt-get install -y zsh-autosuggestions zsh-syntax-highlighting fontconfig unzip

# Fast tools available from apt. Signature-verified by apt itself, so these
# need no SHA256 pin. Installed one at a time so a package missing from a
# future base image warns instead of failing the whole build.
for pkg in jq ripgrep fd-find hyperfine sd mawk; do
  if ! sudo apt-get install -y "$pkg"; then
    echo "WARNING: apt package '$pkg' unavailable, skipping" >&2
  fi
done

# Debian names the fd binary fdfind to avoid a collision; expose it as fd.
if command -v fdfind > /dev/null && ! command -v fd > /dev/null; then
  sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
fi

curl -fsSL -o "$tmp/starship.tar.gz" \
  "https://github.com/starship/starship/releases/download/${STARSHIP_VERSION}/starship-${STARSHIP_TARGET}.tar.gz"
echo "${STARSHIP_SHA256}  ${tmp}/starship.tar.gz" | sha256sum -c -
sudo tar -xzf "$tmp/starship.tar.gz" -C /usr/local/bin

curl -fsSL -o "$tmp/jbm.tar.xz" \
  "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERDFONT_VERSION}/JetBrainsMono.tar.xz"
echo "${NERDFONT_SHA256}  ${tmp}/jbm.tar.xz" | sha256sum -c -
sudo mkdir -p /usr/share/fonts/jetbrains-mono
sudo tar -xJf "$tmp/jbm.tar.xz" -C /usr/share/fonts/jetbrains-mono
sudo fc-cache -fv

# ast-grep: structural code search, so the agent matches syntax instead of
# guessing regex across several rounds.
curl -fsSL -o "$tmp/ast-grep.zip" \
  "https://github.com/ast-grep/ast-grep/releases/download/${ASTGREP_VERSION}/app-${RUST_TARGET}.zip"
echo "${ASTGREP_SHA256}  ${tmp}/ast-grep.zip" | sha256sum -c -
unzip -qo "$tmp/ast-grep.zip" -d "$tmp/ast-grep"
sudo install -m 0755 "$tmp/ast-grep/ast-grep" /usr/local/bin/ast-grep
# The archive also ships an `sg` alias. Deliberately not installed: it would
# shadow util-linux's setgid `sg` on PATH.

# uv: Python runner and installer, replaces pip/venv for throwaway scripts.
curl -fsSL -o "$tmp/uv.tar.gz" \
  "https://github.com/astral-sh/uv/releases/download/${UV_VERSION}/uv-${RUST_TARGET}.tar.gz"
echo "${UV_SHA256}  ${tmp}/uv.tar.gz" | sha256sum -c -
tar -xzf "$tmp/uv.tar.gz" -C "$tmp"
sudo install -m 0755 "$tmp/uv-${RUST_TARGET}/uv" /usr/local/bin/uv
sudo install -m 0755 "$tmp/uv-${RUST_TARGET}/uvx" /usr/local/bin/uvx

# duckdb: queries CSV/JSON/Parquet in place, no import step and no pandas.
curl -fsSL -o "$tmp/duckdb.zip" \
  "https://github.com/duckdb/duckdb/releases/download/${DUCKDB_VERSION}/duckdb_cli-linux-${DUCKDB_ARCH}.zip"
echo "${DUCKDB_SHA256}  ${tmp}/duckdb.zip" | sha256sum -c -
unzip -qo "$tmp/duckdb.zip" -d "$tmp/duckdb"
sudo install -m 0755 "$tmp/duckdb/duckdb" /usr/local/bin/duckdb

cp /tmp/configs/zsh/.zshrc ~/.zshrc
mkdir -p ~/.config
cp /tmp/configs/starship/starship.toml ~/.config/starship.toml
cp /tmp/configs/vim/.vimrc ~/.vimrc
mkdir -p ~/.claude
cp /tmp/configs/claude-code/settings.json ~/.claude/settings.json
cp /tmp/configs/claude-code/statusline.sh ~/.claude/statusline.sh
cp /tmp/configs/claude-code/keybindings.json ~/.claude/keybindings.json
cp /tmp/configs/claude-code/CLAUDE.md ~/.claude/CLAUDE.md
