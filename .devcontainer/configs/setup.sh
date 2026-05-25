#!/usr/bin/env bash
# Provisioning script for the Claude Code devcontainer.
# Invoked by postCreateCommand. Pins versions and verifies SHA256 checksums
# for any binary fetched at container build time so a hijacked release or
# in-flight tampering cannot silently install a different binary.

set -euo pipefail

STARSHIP_VERSION="v1.25.1"
STARSHIP_SHA256="4488c11ca632327d1f1f16fb2f102c0646094c35479cd5435991385da43c61ac"

NERDFONT_VERSION="v3.1.1"
NERDFONT_SHA256="92225abcacf2fe500c59c5f16962528909a0c5caec8e2aa14a6546ff268a1db9"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Claude Code installer. Upstream publishes no separate checksum; trust is TLS
# to claude.ai. Bump or replace with a pinned installer if Anthropic ships one.
curl -fsSL https://claude.ai/install.sh | bash

sudo apt-get update
sudo apt-get install -y zsh-autosuggestions zsh-syntax-highlighting fontconfig

curl -fsSL -o "$tmp/starship.tar.gz" \
  "https://github.com/starship/starship/releases/download/${STARSHIP_VERSION}/starship-x86_64-unknown-linux-gnu.tar.gz"
echo "${STARSHIP_SHA256}  ${tmp}/starship.tar.gz" | sha256sum -c -
sudo tar -xzf "$tmp/starship.tar.gz" -C /usr/local/bin

curl -fsSL -o "$tmp/jbm.tar.xz" \
  "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERDFONT_VERSION}/JetBrainsMono.tar.xz"
echo "${NERDFONT_SHA256}  ${tmp}/jbm.tar.xz" | sha256sum -c -
sudo mkdir -p /usr/share/fonts/jetbrains-mono
sudo tar -xJf "$tmp/jbm.tar.xz" -C /usr/share/fonts/jetbrains-mono
sudo fc-cache -fv

cp /tmp/configs/zsh/.zshrc ~/.zshrc
mkdir -p ~/.config
cp /tmp/configs/starship/starship.toml ~/.config/starship.toml
cp /tmp/configs/vim/.vimrc ~/.vimrc
mkdir -p ~/.claude
cp /tmp/configs/claude-code/settings.json ~/.claude/settings.json
cp /tmp/configs/claude-code/statusline.sh ~/.claude/statusline.sh
cp /tmp/configs/claude-code/keybindings.json ~/.claude/keybindings.json
