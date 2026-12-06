#!/opt/homebrew/bin/bash

# Sick setup script duude
for rc in "$HOME/.config/dots/platform/darwin/.bashrc.d/"*; do
    if [ -f "$rc" ]; then
        . "$rc"
    fi
done;
unset rc
