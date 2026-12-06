#!/bin/bash

export PATH="$HOME/.opencode/bin:$PATH"
# Steam Wayland compatibility
export SDL_VIDEODRIVER='wayland,x11'


# Sick setup script duude
for rc in "$HOME/.config/dots/platform/linux/.bashrc.d/"*; do
    if [ -f "$rc" ]; then
        . "$rc"
    fi
done
unset rc
