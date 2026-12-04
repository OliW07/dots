eval "$(zoxide init bash)"

cd() {
    if [ $# -eq 0 ]; then
        builtin cd ~
    elif [ -d "$1" ]; then
        builtin cd "$1"
    else
        local match
        match=$(zoxide query -l -- "$1" 2>/dev/null | while IFS= read -r line; do
            case "$line" in
                "$PWD"|"$PWD"/*) echo "$line"; break ;;
            esac
        done)
        [ -z "$match" ] && match=$(zoxide query -- "$1" 2>/dev/null)
        if [ -z "$match" ]; then
            echo "cd: no match for '$1'" >&2
            return 1
        fi
        builtin cd "$match"
    fi
}
