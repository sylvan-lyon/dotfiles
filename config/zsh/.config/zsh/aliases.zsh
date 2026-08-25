# eza
alias ls='eza'
alias ll='eza -l'
alias tree='eza --tree'

# bat
alias cat='bat --plain'

# docker (podman is Linux-only)
if [[ "$(uname)" == "Linux" ]]; then
    alias docker='podman'
fi

# ftp
alias ftp='lftp'

# fastfetch
alias ff='fastfetch'
