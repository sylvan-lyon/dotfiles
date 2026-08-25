# secret keys
if [[ -f "$ZDOTDIR/secret.zsh" ]]; then
    source "$ZDOTDIR/secret.zsh" 
fi

# cargo
if [[ -r "$HOME/.cargo/env" ]]; then
    . "$HOME/.cargo/env"
else
    print -P "cargo not installed"
fi

# golang
export GOPATH=$HOME/.go
export PATH="$GOPATH/bin":$PATH

# editor
export EDITOR=nvim

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
