#!/bin/sh

# Open a local file in Zen browser
open() {
    setsid flatpak run app.zen_browser.zen "file://$PWD/$1" </dev/null >/dev/null 2>&1 &
    disown
}

zmv() {
    local file="$1"
    local targetPath="$2"
    local name="$3"

    local absPath
    absPath=$(zoxide query "$targetPath")

    mkdir -p "$absPath"

    if [ -z "$targetPath" ]; then
        echo "Could not find a matching absolute path for '$targetPath'"
        return 1
    fi

    if [ -n "$name" ]; then
        mv "$file" "$absPath/$name"
    else
        mv "$file" "$absPath/"
    fi

}

remind() {
    notify-send "Terminal task completed" "You can now continue working"
}
