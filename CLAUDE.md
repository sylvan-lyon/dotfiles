# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository overview

This is a cross-platform dotfiles repo with **Tier 1 support for Linux, macOS, and Windows**. Deployment uses **GNU Stow** on Linux/macOS and a custom PowerShell script on Windows. Each tool's configuration lives under `config/<name>/.config/<name>/` — the `.config` directory inside each app folder is the stow package root, so `stow <name> -t $HOME` creates symlinks at the correct XDG paths.

## Deployment

```bash
# Linux
./deploy/linux.sh

# macOS (same as Linux, delegates to linux.sh)
./deploy/macos.sh
```

```powershell
# Windows
.\deploy\windows.ps1
```

The Linux/macOS deploy script uses stow and skips Linux-only packages (`hypr`, `niri`) on macOS. The Windows deploy script maintains an explicit mapping array (`$Configs`) because stow is not available. Each entry maps source → XDG path → program-specific path.

## Config architecture

### Shell: Zsh (Unix primary — Linux + macOS)

`config/zsh/.zshenv` sets XDG base directories and `ZDOTDIR=$HOME/.config/zsh`. The `.zshrc` sources modular files in order:

| File | Purpose |
|------|---------|
| `env.zsh` | Environment variables, toolchain paths (cargo, go, bun), `$EDITOR` |
| `aliases.zsh` | Shell aliases (Linux-only: `docker=podman`) |
| `scripts.zsh` | Custom shell functions (yazi wrapper, proxy, cross-platform conda) |
| `plugins.zsh` | Custom plugin manager (`zplugin_*` functions) — clones git repos to `$XDG_DATA_HOME/zsh/plugins/` and sources them |
| `bindkey.zsh` | Zsh keybindings, multi-platform clipboard (`wl-copy`/`pbcopy`/`xclip`/`clip.exe`) |
| `secret.zsh` | Secrets (gitignored, sourced if present) |

Plugins: fast-syntax-highlighting, zsh-completions, zsh-autosuggestions, fzf-tab.

### Shell: PowerShell (Windows primary)

`config/pwsh/.config/powershell/Microsoft.PowerShell_profile.ps1` — starship prompt, zoxide, fzf integration, aliases (`cat=bat`, `tree=eza`, `ff=fastfetch`), yazi wrapper, proxy function, PATH setup for cargo/bun/go.

### Terminal: Wezterm (cross-platform primary)

Lua-based, modular structure:
- `wezterm.lua` — entry point, builds config via `wezterm.config_builder()`
- `style.lua` — fonts (cross-platform fallback chain), colors, platform-specific window chrome/opacity
- `palettes.lua` — Catppuccin Mocha palette definition
- `domains.lua` — WSL domain config (Windows only)
- `utils.lua` — platform detection (`is_windows()`, `is_linux()`, `is_macos()`)
- `bindings/` — keybindings, mouse bindings, tmux-mode bindings
- `events/` — tab title formatting, left/right status bar

On Windows, `gui-startup` event centers the window and `default_prog` is `pwsh`. Disables all default key/mouse bindings and replaces them with custom ones.

### Terminal: Ghostty (Linux/macOS alternative)

Simpler flat config file at `config/ghostty/.config/ghostty/config`. Catppuccin theme, background blur, Maple Mono font. Includes a custom `cursor_smear_fade.glsl` shader. The `quit-after-last-window-closed = false` setting is a Linux-specific optimization.

### Wayland Compositor: niri (Linux-only)

`config/niri/.config/niri/config.kdl` is the main entry point. Uses KDL format with `include` directives:
- `animations.kdl` — spring-based animation curves
- `binds.kdl` — main keybindings (Mod = Super, HJKL navigation, workspaces)
- `layout.kdl` — focus rings, gaps, column widths, tab indicators
- `windowrules.kdl` — per-app window rules (floating, geometry, border)
- `noctalia/binds.kdl` — media keys and shell integration via noctalia
- `noctalia/blur.kdl` — blur settings overrides

### Wayland Compositor: Hyprland (Linux-only)

`config/hypr/.config/hypr/hyprland.lua` — Lua-based config using the `hl.*` API. Modular: `startup.lua`, `scrolling.lua`, `keybind.lua`, `window_rule.lua`. Uses scrolling layout with explicit column widths matching the niri config.

### Editor: Neovim

Uses **lazy.nvim** with a flat plugin spec structure. Architecture:

```
init.lua                  # Entry point: loads config modules in order
lua/config/
  options.lua             # vim.opt settings
  keymaps.lua             # Global keymaps (leader = space)
  autocmds.lua            # Yank highlight, filetype tab options, treesitter auto-enable
  lazy.lua                # lazy.nvim bootstrap + setup
lua/plugins/
  <name>.lua              # One file per plugin (auto-imported as spec)
  config/<name>.lua       # Complex plugin configs (heirline, snacks, mini, dap)
lua/utils.lua             # Shared utilities: platform detection, keyset() wrapper
after/lsp/                # Per-language LSP overrides (rust_analyzer, bashls)
```

Key plugins: blink (completion), snacks (picker/utils), heirline (statusline), gitsigns, mini.nvim modules, nvim-treesitter, nvim-lspconfig + mason, flash (motion), grug-far (search/replace).

**LSP design**: `lua/plugins/lsp.lua` defines a `default_enabled` list of language servers. On attach, it sets up a standard keymap (gr* for LSP actions, [d/]d for diagnostics, K for hover). It also loads a **project-local `.lsp.lua`** file from the cwd, allowing per-project LSP config overrides. The file should return `table<string, vim.lsp.Config>`.

**Plugin version locking**: `lazy-lock.json` is committed — plugin versions are reproducible.

### Multiplexer: tmux (Unix-only)

Prefix: `C-space`. Uses **tpm** (Tmux Plugin Manager) with plugins: catppuccin/tmux, smart-splits.nvim. Catppuccin Mocha theme with custom status bar formatting. Vim-style copy mode (`mode-keys vi`). HJKL pane navigation, Ctrl+HJKL for resizing.

### File manager: Yazi

Cross-platform with custom plugins: `git.yazi` (git status indicators), `full-border.yazi` (border styling), `starship.yazi` (starship prompt in Yazi). Catppuccin Mocha flavor. Openers use platform-specific commands with `for = "windows"` / `for = "unix"` guards.

### Prompt: Starship

Single `starship.toml` config — applies to any shell that invokes `starship init`.

### System info: Fastfetch

JSONC config with custom ASCII art (creeper from Minecraft).

### Other utilities

- **btop**: Resource monitor with Catppuccin Mocha theme
- **bat**: Syntax highlighter with Catppuccin tmTheme files
- **tealdeer**: `tldr` client config

## Cross-platform patterns

- **Deploy scripts**: `linux.sh` handles both Linux and macOS (detects OS via `uname`, skips `LINUX_ONLY_PACKAGES` on macOS). `macos.sh` is a thin wrapper. `windows.ps1` uses explicit path mappings.
- **Linux-only packages**: `hypr` and `niri` (Wayland compositors). The deploy scripts skip them on macOS/Windows.
- **Wezterm**: `utils.is_windows()`/`is_linux()`/`is_macos()` guards WSL domains, window decorations, background opacity, and default shell (`pwsh` on Windows).
- **Neovim**: `utils.lua` provides `is_windows`, `is_linux`, `is_macos`, `is_unix_like` from `vim.uv.os_uname()`.
- **Zsh**: `$(uname)` guards for Linux-only features (proxy auto-start, podman alias). Multi-platform clipboard detection in bindkey.zsh.
- **Fonts**: Primary font is Maple Mono NF CN with broad fallback chain (JetBrainsMono, Menlo, SF Mono, Cascadia Code, Consolas).

## Theme

Everything uses **Catppuccin Mocha** (dark) with occasional Latte (light) for apps that support theme switching. The palette is warm/purple-leaning pastels.