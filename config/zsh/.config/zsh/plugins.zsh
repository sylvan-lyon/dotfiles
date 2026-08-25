# plugin home
ZPLUGIN_HOME=$XDG_DATA_HOME/zsh/plugins

zplugin_install() {
    local plugin_path="${ZPLUGIN_HOME}/${1}"
    if [[ ! -d $plugin_path ]]; then
        mkdir -p $plugin_path
        echo "Installing ${1} ..."
        git clone --depth=1 "https://github.com/${1}.git" "$plugin_path" \
            || { echo "failed to install ${1}" >&2; return 1; }
    fi
}

zplugin_load() {
    local plugin_entry="${ZPLUGIN_HOME}/${1}/${1:t}.plugin.zsh"
    if [[ ! -f ${plugin_entry} ]]; then
        zplugin_install $1 || return 1;
    fi
    source "${plugin_entry}"
}

zplugin_update() {
    for plugin in "$ZPLUGIN_HOME"/*/*; do
        echo "Updating ${plugin:t2}..."
        git -C "$plugin" pull --ff-only
    done
}

zplugin_remove() {
    for plugin_spec in $*; do
        local plugin_path="${ZPLUGIN_HOME}/${plugin_spec}"
        if [[ ! -d $plugin_path ]]; then
            echo "${plugin_spec} is not installed, so nothing happened"
        else
            rm -rf $plugin_path
        fi
    done
}

# plugin manifest
zplugin_load zdharma-continuum/fast-syntax-highlighting
zplugin_load zsh-users/zsh-completions
zplugin_load zsh-users/zsh-autosuggestions
zplugin_load Aloxaf/fzf-tab

# completion
autoload -Uz compinit && compinit

# fzf-tab configuration
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':fzf-tab:*' switch-group '<' '>'
