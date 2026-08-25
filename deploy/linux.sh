#!/usr/bin/env bash
set -euo pipefail

if ! command -v stow > /dev/null; then
    echo '`stow` is not installed!'
    echo '  Linux: sudo apt install stow / sudo dnf install stow / sudo pacman -S stow'
    echo '  macOS: brew install stow'
    exit 1
fi

# Ensure XDG_CONFIG_HOME is set (macOS doesn't set it by default)
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

cd "$(dirname "$0")/../config"

# Packages that are Linux-only (Wayland compositors, etc.)
LINUX_ONLY_PACKAGES=("hypr" "niri")

if [[ "$(uname)" == "Darwin" ]]; then
    echo "Detected macOS — skipping Linux-only packages: ${LINUX_ONLY_PACKAGES[*]}"
fi

echo 'Deploying configuration...'

for folder in */
do
    folder="${folder%/}"
    # Skip Linux-only packages on macOS
    if [[ "$(uname)" == "Darwin" ]] && [[ " ${LINUX_ONLY_PACKAGES[*]} " =~ " ${folder} " ]]; then
        echo "  skipping ${folder} (Linux-only)"
        continue
    fi
    stow "$folder" --no-folding -t "$HOME"
done

echo "Done!"
