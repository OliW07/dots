#!/bin/sh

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
    os-notify "Terminal task completed" "You can now continue working"
}
