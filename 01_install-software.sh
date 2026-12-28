#!/bin/bash

set -e

sudo apt update && sudo apt upgrade -y
sudo apt install -y \
    tmux \
    ripgrep \
    lazygit \
    emacs-nox \
    xclip \
    git \
    curl \
    zsh \
    build-essential \
    aspell aspell-en aspell-de \
    jq \
    python3-venv \
    pipx \
    nodejs \
    npm \
    guile-3.0 \
    pandoc \
    sc-im \
    mc \
    gdu \
    htop \
    mutt \
    rclone \
    chrony \
    openssh-server

sudo apt autoremove -y

# neovim: the Debian package is too old, so install the latest upstream release.
# Run this script again to update. The tarball is for arm64, like the VM.
sudo apt remove -y neovim || true
NVIM_TMP=$(mktemp -d)
curl -fL -o $NVIM_TMP/nvim.tar.gz \
    https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz
sudo rm -rf /opt/nvim
sudo mkdir -p /opt/nvim
sudo tar -xzf $NVIM_TMP/nvim.tar.gz -C /opt/nvim --strip-components=1
sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
rm -rf $NVIM_TMP

# return free blocks to the host (the VM disk uses discard=unmap)
sudo systemctl enable --now fstrim.timer

# GUI applications (thunderbird, brave) are not installed: the workspace has no desktop.
