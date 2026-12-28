#!/bin/bash

set -e

mkdir -p $HOME/.bin

mkdir -p $HOME/projects

# time sync: the guest clock stops while the host sleeps, so let chrony step it
sudo apt install -y chrony
# maxpoll 6 caps the poll interval at 64s, so the clock catches up soon after the host wakes
printf 'makestep 1 -1\nmaxpoll 6\n' | sudo tee /etc/chrony/conf.d/makestep.conf
sudo systemctl restart chrony

# shell
if [ ! -d $HOME/projects/my-shell ]; then
  (cd $HOME/projects && git clone https://github.com/thomasvolk/my-shell.git)
fi
(cd $HOME/projects/my-shell && ./bootstrap.sh)

source $HOME/.env

# tmux
if [ ! -d $HOME/projects/my-tmux-config ]; then
  (cd $HOME/projects && git clone https://github.com/thomasvolk/my-tmux-config.git)
  if [ -f $HOME/.tmux.conf ]; then
    mv $HOME/.tmux.conf $HOME/.tmux.conf_BAK
  fi
  ln -s $HOME/projects/my-tmux-config/dot_tmux.conf $HOME/.tmux.conf
fi

# emacs
if [ ! -d $HOME/projects/my-emacs-config ]; then
  (cd $HOME/projects && git clone https://github.com/thomasvolk/my-emacs-config.git)
  (cd $HOME/projects/my-emacs-config && make)
fi

# neovim
if [ ! -d $HOME/projects/my-neovim-config ]; then
  (cd $HOME/projects && git clone https://github.com/thomasvolk/my-neovim-config.git)
  if [ ! -d $HOME/.config ]; then
    mkdir -p $HOME/.config
  fi
  if [ -d $HOME/.config/nvim ]; then
    mv $HOME/.config/nvim $HOME/.config/nvim_BAK
  fi
  ln -s $HOME/projects/my-neovim-config/nvim $HOME/.config/nvim
fi

# software
# Debian marks system Python as externally managed (PEP 668): use pipx instead of pip
pipx ensurepath
export PATH="$HOME/.local/bin:$PATH"
pipx install 'python-lsp-server[all]'
pipx inject python-lsp-server pylint
pipx install uv
# global npm packages go to the home directory, so no sudo is needed
npm config set prefix "$HOME/.local"
npm install -g @github/copilot-language-server
npm install -g tree-sitter-cli
npm i -g bash-language-server
