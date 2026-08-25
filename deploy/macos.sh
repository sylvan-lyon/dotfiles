#!/usr/bin/env bash
# macOS deploy script — delegates to the cross-platform stow-based deployer
# Prerequisite: stow installed via Homebrew (brew install stow)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$SCRIPT_DIR/linux.sh"