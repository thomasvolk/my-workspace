#!/bin/bash

set -e

sudo apt update && sudo apt upgrade -y
sudo apt install -y \
    tmux \
    neovim \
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
    opam \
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

# return free blocks to the host (the VM disk uses discard=unmap)
sudo systemctl enable --now fstrim.timer

# GUI applications (thunderbird, brave) are not installed: the workspace has no desktop.
