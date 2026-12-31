#!/bin/bash

# source that important stuff
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# personal playhouse
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Universal OS scripts
for rc in "$HOME/.config/dots/.bashrc.d/"*; do
    if [ -f "$rc" ]; then
        . "$rc"
    fi
done
unset rc

case "$OSTYPE" in
darwin*)
    . "$HOME/.config/dots/platform/darwin/.bashrc"
    ;;
linux*)
    . "$HOME/.config/dots/platform/linux/.bashrc"
    ;;
esac

export PATH="$HOME/.opencode/bin:$PATH"
export LLAMA_CACHE="$HOME/dev/local-ai/.cache"

export EDITOR="nvim"
export VISUAL="nvim"
