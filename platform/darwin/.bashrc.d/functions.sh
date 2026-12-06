#!/opt/homebrew/bin/bash

os-notify () {
    terminal-notifier -title "$1" -message "$2"
}
