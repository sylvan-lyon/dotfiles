# yazi 集成
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# path
function path() {
    echo -e ${PATH//:/\\n}
}

# fpath
function fpath() {
    echo -e ${FPATH//:/\\n}
}

# config
function config() {
    [[ -z $1 ]] && echo "usage: config <name> [-f]" && return 0

    # keep cd - history quietly
    cd - &> /dev/null && local prev_path=$(pwd)
    cd - &> /dev/null && local now_path=$(pwd)

    local config_path="${XDG_CONFIG_HOME:-$HOME/.config}/${1}"
    # mkdir if not present
    if [[ ! -d $config_path ]]; then
        if [[ $2 == "-f" ]]; then
            mkdir $config_path
        else
            echo "no target found, use \`-f\` to force create" && return 2
        fi
    fi
    # cd into config home and open editor
    cd $config_path
    $EDITOR

    # resume it
    cd $prev_path && cd $now_path
}

# lazy load conda (cross-platform)
function conda() {
    unset conda
    local conda_activate
    for candidate in \
        /opt/miniconda3/bin/activate \
        "$HOME/miniconda3/bin/activate" \
        "$HOME/anaconda3/bin/activate" \
        "/opt/homebrew/anaconda3/bin/activate"; do
        [[ -f "$candidate" ]] && { conda_activate="$candidate"; break; }
    done
    if [[ -z "$conda_activate" ]] && command -v conda >/dev/null 2>&1; then
        conda_activate="$(dirname "$(dirname "$(which conda)")")/bin/activate"
    fi
    if [[ -n "$conda_activate" ]]; then
        source "$conda_activate" 2>/dev/null
    else
        echo "conda not found" >&2
        return 1
    fi
    conda "$@"
}

# proxy tool
function proxy() {
    case "$1" in
        on)
            url="${2:-http://localhost:7890}"
            export http_proxy="$url" https_proxy="$url" all_proxy="$url"
            export HTTP_PROXY="$url" HTTPS_PROXY="$url" ALL_PROXY="$url"
            export no_proxy="127.0.0.1,localhost,[::1],192.168.1.0/24"
            git config --global http.proxy "$url"
            git config --global https.proxy "$url"
            echo "Proxy enabled: $url"
            ;;
        off)
            unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY
            git config --global --unset http.proxy 2>/dev/null
            git config --global --unset https.proxy 2>/dev/null
            echo "Proxy disabled"
            ;;
        status)
            env | grep -i '_proxy' || echo "No proxy env"
            ;;
        *)
            echo "Usage: proxy on [url] | off | status"
            ;;
    esac
}

# proxy on by default (Linux only)
if [[ "$(uname)" == "Linux" ]]; then
    proxy on > /dev/null 2>&1
fi
