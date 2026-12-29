#!/bin/bash

os-notify() {
    notify-send "$1" "$2"
}

llama() {
    case "$1" in
        start|stop) systemctl --user "$1" llama.service ;;
        *) echo "Usage: llama {start|stop}" >&2; return 2 ;;
    esac
}

# Open a local file in Zen browser
open() {
    setsid flatpak run app.zen_browser.zen "file://$PWD/$1" </dev/null >/dev/null 2>&1 &
    disown
}
