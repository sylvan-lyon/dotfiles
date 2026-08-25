# ============================================================
# Microsoft.PowerShell_profile.ps1
# Cross-platform PowerShell 7+ profile
# ============================================================

# --------- Readline keybind --------
Set-PSReadLineOption -EditMode Emacs

# -------- Prompt (Starship) --------
$ENV:STARSHIP_CONFIG = "$HOME\.config\starship.toml"
Invoke-Expression (&starship init powershell)

# -------- Directory Jumping (Zoxide) --------
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# -------- FZF --------
$ENV:FZF_DEFAULT_OPTS = @"
--color=bg+:#1e1e2e,spinner:#585b70,hl:#eba0ac
--color=fg:#a6adc8,header:#cba6f7,info:#89b4fa,pointer:#a6e3a1
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8
--color=selected-bg:#11111B
--color=border:#9399b2,label:#cdd6f4
--prompt="`$ "
--pointer=">"
--marker="`u{2713}"
--scrollbar="`u{2590}"
"@

# FZF PSReadLine integration (if PSFzf module is installed)
if (Get-Module -ListAvailable -Name PSFzf) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# -------- Environment --------
$ENV:EDITOR = "nvim"

# Rust/Cargo
$CARGO_PATH = "$HOME\.cargo\bin"
if (Test-Path $CARGO_PATH) {
    $ENV:PATH = "$CARGO_PATH;$ENV:PATH"
}

# Bun
$BUN_PATH = "$HOME\.bun\bin"
if (Test-Path $BUN_PATH) {
    $ENV:PATH = "$BUN_PATH;$ENV:PATH"
}

# Go
$GO_PATH = "$HOME\go\bin"
if (Test-Path $GO_PATH) {
    $ENV:PATH = "$GO_PATH;$ENV:PATH"
}

# -------- Aliases --------
function ll { eza -l @args }
function ls { eza @args }
function tree { eza --tree --icons=auto --color=auto @args }
Set-Alias -Name cat -Value bat
Set-Alias -Name ff -Value fastfetch

# -------- Functions --------

# Yazi wrapper: cd into the last directory on exit
function y {
    $tmp = [System.IO.Path]::GetTempFileName()
    yazi @args --cwd-file $tmp
    $cwd = Get-Content $tmp
    if ($cwd -and $cwd -ne $PWD.Path) {
        Set-Location $cwd
    }
    Remove-Item $tmp -Force
}

# Proxy management
function proxy {
    param(
        [Parameter(Position = 0)]
        [ValidateSet("on", "off", "status")]
        [string]$Action = "status",
        [string]$Url = "http://localhost:7890"
    )
    switch ($Action) {
        "on" {
            $ENV:HTTP_PROXY = $Url
            $ENV:HTTPS_PROXY = $Url
            $ENV:ALL_PROXY = $Url
            $ENV:http_proxy = $Url
            $ENV:https_proxy = $Url
            $ENV:all_proxy = $Url
            git config --global http.proxy $Url
            git config --global https.proxy $Url
            Write-Host "Proxy enabled: $Url"
        }
        "off" {
            Remove-Item Env:HTTP_PROXY, Env:HTTPS_PROXY, Env:ALL_PROXY, Env:http_proxy, Env:https_proxy, Env:all_proxy -ErrorAction SilentlyContinue
            git config --global --unset http.proxy 2>$null
            git config --global --unset https.proxy 2>$null
            Write-Host "Proxy disabled"
        }
        "status" {
            Get-ChildItem Env: | Where-Object { $_.Name -like "*proxy*" -or $_.Name -like "*PROXY*" }
        }
    }
}

# Display PATH on separate lines
function path {
    $ENV:PATH -split ';' | ForEach-Object { Write-Host $_ }
}

# Open config directory in editor
function config {
    param([string]$Name)
    if (-not $Name) {
        Write-Host "usage: config <name> [-f]"
        return
    }
    $configPath = "$ENV:XDG_CONFIG_HOME\$Name"
    if (-not (Test-Path $configPath)) {
        Write-Host "no target found: $configPath"
        return
    }
    nvim $configPath
}
