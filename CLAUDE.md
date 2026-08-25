# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository overview

This is a dotfiles repo managed with **GNU Stow** (Linux) and a custom PowerShell script (Windows). Each tool's configuration lives under `config/<name>/.config/<name>/` — the `.config` directory inside each app folder is the stow package root, so `stow <name> -t $HOME` creates symlinks at the correct XDG paths.

## Deployment

```bash
# Linux: stows every config directory into $HOME
cd config && for d in */; do stow "${d%/}" -t "$HOME"; done
# Or use the deploy script:
./deploy/linux.sh
```

```powershell
# Windows
.\deploy\windows.ps1
```

The Windows deploy script maintains an explicit mapping array (`$Configs`) because stow is not available. Each entry maps source → XDG path → program-specific path.

## Config architecture

### Shell: Zsh (primary Linux shell)

`config/zsh/.zshenv` sets XDG base directories and `ZDOTDIR=$HOME/.config/zsh`. The `.zshrc` sources modular files in order:

| File | Purpose |
|------|---------|
| `env.zsh` | Environment variables, toolchain paths (cargo, go, bun), `$EDITOR` |
| `aliases.zsh` | Shell aliases |
| `scripts.zsh` | Custom shell functions |
| `plugins.zsh` | Custom plugin manager (`zplugin_*` functions) — clones git repos to `$XDG_DATA_HOME/zsh/plugins/` and sources them |
| `bindkey.zsh` | Zsh keybindings |
| `secret.zsh` | Secrets (gitignored, sourced if present) |

Plugins: fast-syntax-highlighting, zsh-completions, zsh-autosuggestions, fzf-tab.

### Shell: Nushell (Windows shell)

`config/nushell/.config/nushell/config.nu` — custom commands, aliases, and environment. Scripts live in `scripts/` (smart-archive, smart-extract, completions). Vendor autoload for starship and zoxide.

### Terminal: Wezterm (cross-platform primary)

Lua-based, modular structure:
- `wezterm.lua` — entry point, builds config via `wezterm.config_builder()`
- `style.lua` — fonts, colors, window chrome, cursor
- `palettes.lua` — Catppuccin Mocha palette definition
- `domains.lua` — WSL domain config (Windows only)
- `bindings/` — keybindings, mouse bindings, tmux-mode bindings
- `events/` — tab title formatting, left/right status bar

On Windows, `gui-startup` event centers the window. Disables all default key/mouse bindings and replaces them with custom ones.

### Terminal: Ghostty (Linux alternative)

Simpler flat config file at `config/ghostty/.config/ghostty/config`. Catppuccin theme, background blur, Maple Mono font. Includes a custom `cursor_smear_fade.glsl` shader.

### Wayland Compositor: niri (primary)

`config/niri/.config/niri/config.kdl` is the main entry point. Uses KDL format with `include` directives:
- `animations.kdl` — spring-based animation curves
- `binds.kdl` — main keybindings (Mod = Super, HJKL navigation, workspaces)
- `layout.kdl` — focus rings, gaps, column widths, tab indicators
- `windowrules.kdl` — per-app window rules (floating, geometry, border)
- `noctalia/binds.kdl` — media keys and shell integration via noctalia
- `noctalia/blur.kdl` — blur settings overrides

### Wayland Compositor: Hyprland (alternative, new)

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

Key plugins: blink (completion), snacks (picker/utils), heirline (statusline), conform (formatting), gitsigns, mini.nvim modules, nvim-treesitter, nvim-lspconfig + mason, flash (motion), grug-far (search/replace).

**LSP design**: `lua/plugins/lsp.lua` defines a `default_enabled` list of language servers. On attach, it sets up a standard keymap (gr* for LSP actions, [d/]d for diagnostics, K for hover). It also loads a **project-local `.lsp.lua`** file from the cwd, allowing per-project LSP config overrides. The file should return `table<string, vim.lsp.Config>`.

**Plugin version locking**: `lazy-lock.json` is committed — plugin versions are reproducible.

**Formatter**: `stylua.toml` at the nvim config root (currently empty — uses defaults).

### Multiplexer: tmux

Prefix: `C-space`. Uses **tpm** (Tmux Plugin Manager) with plugins: catppuccin/tmux, smart-splits.nvim. Catppuccin Mocha theme with custom status bar formatting (left: session name + path, right: command + time). Vim-style copy mode (`mode-keys vi`). HJKL pane navigation, Ctrl+HJKL for resizing.

### File manager: Yazi

Custom plugins in `plugins/`: `git.yazi` (git status indicators), `full-border.yazi` (border styling), `starship.yazi` (starship prompt in Yazi). Catppuccin Mocha flavor.

### Prompt: Starship

Single `starship.toml` config — applies to any shell that invokes `starship init`.

### System info: Fastfetch

JSONC config with custom ASCII art (creeper from Minecraft).

### Other utilities

- **btop**: Resource monitor with Catppuccin Mocha theme
- **bat**: Syntax highlighter with Catppuccin tmTheme files
- **tealdeer**: `tldr` client config

## Cross-platform patterns

- Wezterm: `utils.is_windows()` guards WSL domains, window decorations, background opacity
- Nushell: Windows-specific commands (mklink, gsudo), `env.nu` for PATH setup
- Both Wezterm and nushell use Maple Mono NF CN as primary font with JetBrainsMono Nerd Font as fallback

## Theme

Everything uses **Catppuccin Mocha** (dark) with occasional Latte (light) for apps that support theme switching. The palette is warm/purple-leaning pastels.