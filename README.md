## Installation

### Linux

> Prerequisites:
> - `stow` installed (sudo apt install stow / sudo dnf install stow)
> - [Maple Mono NF CN](https://github.com/subframe7536/maple-font) font installed (place in ~/.local/share/fonts/ and run fc-cache -fv)

```bash
git clone https://github.com/sylvan-lyon/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./deploy/linux.sh
```

### macOS

> Prerequisites:
> - [Homebrew](https://brew.sh) installed
> - `brew install stow`
> - [Maple Mono NF CN](https://github.com/subframe7536/maple-font) font installed (download and double-click to install via Font Book)

```bash
git clone https://github.com/sylvan-lyon/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./deploy/macos.sh
```

### Windows

> Prerequisites:
> - [PowerShell 7+](https://github.com/PowerShell/PowerShell) (pwsh)
> - [Maple Mono NF CN](https://github.com/subframe7536/maple-font) font installed (download and right-click → Install)

```powershell
git clone https://github.com/sylvan-lyon/dotfiles.git ~\.dotfiles
cd ~/.dotfiles
.\deploy\windows.ps1
```

### Font

The primary font is [Maple Mono NF CN](https://github.com/subframe7536/maple-font) (a Nerd Font patched monospace with CJK support). Wezterm and other configs fall back to JetBrainsMono Nerd Font, Menlo (macOS), Cascadia Code (Windows), and Consolas (Windows) if Maple Mono is unavailable.