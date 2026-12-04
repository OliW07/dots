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

# Sick setup script duude
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

export PATH="$HOME/.opencode/bin:$PATH"

# Steam Wayland compatibility
export SDL_VIDEODRIVER='wayland,x11'

export EDITOR="nvim"
export VISUAL="nvim"
