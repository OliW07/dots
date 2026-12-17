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

# A frozen backup config to be used to edit the main neovim config when broken.
bnvim () {
    local backupPath="/home/oliver/.local/dotsbak"
    if [ ! -d "$backupPath" ]; then
        local KNOWN_GOOD_COMMIT=ad983569a4df81da7b5dfdaeb1fe0673f0aa3180
        git -C "$HOME/.config/dots" worktree add --detach "$backupPath" "$KNOWN_GOOD_COMMIT"
    fi
    nvim -u "$backupPath/nvim/init.lua" "$@"
}
