#!/bin/bash

os-notify() {
    notify-send "$1" "$2"
}

# Open a local file in Zen browser
open() {
    setsid flatpak run app.zen_browser.zen "file://$PWD/$1" </dev/null >/dev/null 2>&1 &
    disown
}
