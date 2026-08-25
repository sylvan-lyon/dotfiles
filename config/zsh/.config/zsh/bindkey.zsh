bindkey -e

# open buffer line in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line

copy-buffer() {
    if command -v wl-copy >/dev/null 2>&1; then
        echo -n "$BUFFER" | wl-copy
    elif command -v pbcopy >/dev/null 2>&1; then
        echo -n "$BUFFER" | pbcopy
    elif command -v clip.exe >/dev/null 2>&1; then
        echo -n "$BUFFER" | clip.exe
    elif command -v xclip >/dev/null 2>&1; then
        echo -n "$BUFFER" | xclip -selection clipboard
    elif command -v xsel >/dev/null 2>&1; then
        echo -n "$BUFFER" | xsel --clipboard --input
    else
        zle -M "No clipboard tool found. Install wl-copy, pbcopy, xclip, or clip.exe"
        return 1
    fi
    zle -M "Copied to clipboard"
}
zle -N copy-buffer
bindkey '^xc' copy-buffer
