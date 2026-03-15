FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Avoid prompts during package installation
ARG DEBIAN_FRONTEND=noninteractive

# Install basic tools
RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    build-essential \
    ca-certificates \
    gnupg \
    zsh \
    bat \
    unzip \
    fontconfig \
    && rm -rf /var/lib/apt/lists/*

# Install zsh plugins
RUN apt-get update && apt-get install -y \
    zsh-autosuggestions \
    zsh-syntax-highlighting \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js 22 LTS
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Python 3.12
RUN apt-get update && apt-get install -y \
    python3.12 \
    python3.12-venv \
    python3-pip \
    && ln -sf /usr/bin/python3.12 /usr/bin/python \
    && ln -sf /usr/bin/python3.12 /usr/bin/python3 \
    && rm -rf /var/lib/apt/lists/*

# Install Go
RUN curl -fsSL https://go.dev/dl/go1.22.2.linux-amd64.tar.gz | tar -C /usr/local -xzf - \
    && echo 'export PATH=$PATH:/usr/local/go/bin' >> /etc/profile.d/go.sh

# Install Starship prompt
RUN curl -sS https://starship.rs/install.sh | sh -s -- -y

# Install JetBrains Mono Nerd Font
RUN mkdir -p /usr/share/fonts/jetbrains-mono \
    && curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/JetBrainsMono.tar.xz \
    | tar -xJf - -C /usr/share/fonts/jetbrains-mono \
    && fc-cache -fv

# Set up vscode user
USER vscode
WORKDIR /home/vscode

# Create config directories
RUN mkdir -p /home/vscode/.config/starship

# Copy zsh configuration
COPY --chown=vscode:vscode zsh/.zshrc /home/vscode/.zshrc

# Copy starship configuration
COPY --chown=vscode:vscode starship/starship.toml /home/vscode/.config/starship.toml

# Copy vim configuration
COPY --chown=vscode:vscode vim/.vimrc /home/vscode/.vimrc

# Copy Claude Code configuration
RUN mkdir -p /home/vscode/.claude
COPY --chown=vscode:vscode claude-code/settings.json /home/vscode/.claude/settings.json
COPY --chown=vscode:vscode claude-code/statusline.sh /home/vscode/.claude/statusline.sh
COPY --chown=vscode:vscode claude-code/keybindings.json /home/vscode/.claude/keybindings.json

# Install Claude Code (standalone binary, not npm)
RUN curl -fsSL https://claude.ai/install.sh | bash

# Set Go path for vscode user
RUN echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> /home/vscode/.zshrc \
    && echo 'export GOPATH=$HOME/go' >> /home/vscode/.zshrc

# Set zsh as default shell
RUN sudo chsh -s /usr/bin/zsh vscode

# Create alias for bat (it's installed as batcat on Ubuntu)
RUN echo 'alias bat="batcat"' >> /home/vscode/.zshrc

ENV SHELL=/usr/bin/zsh
