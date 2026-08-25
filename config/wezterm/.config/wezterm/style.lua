local wezterm = require("wezterm")
local M = {}

M.apply_to = function(config)
    ------------------ 设置字体 ---------------------
    local regular_sized_font = {
        { family = "Maple Mono NF CN",        weight = "Regular" },
        { family = "Maple Mono",              weight = "Regular" },  -- Alternative name
        { family = "JetBrainsMono Nerd Font", weight = "Regular" },
        { family = "JetBrains Mono",          weight = "Regular" },  -- Homebrew name
        { family = "Menlo",                   weight = "Regular" },  -- macOS
        { family = "SF Mono",                 weight = "Regular" },  -- macOS
        { family = "Cascadia Code",           weight = "Regular" },  -- Windows
        { family = "Consolas",                weight = "Regular" },  -- Windows
    }

    local bold_sized_font = {
        { family = "Maple Mono NF CN",        weight = "Bold" },
        { family = "Maple Mono",              weight = "Bold" },
        { family = "JetBrainsMono Nerd Font", weight = "Bold" },
        { family = "JetBrains Mono",          weight = "Bold" },
        { family = "Menlo",                   weight = "Bold" },
        { family = "SF Mono",                 weight = "Bold" },
        { family = "Cascadia Code",           weight = "Bold" },
        { family = "Consolas",                weight = "Bold" },
    }

    config.font = wezterm.font_with_fallback(regular_sized_font)
    config.font_size = 10
    config.font_rules = {
        {
            intensity = "Bold",
            font = wezterm.font_with_fallback(bold_sized_font)
        }
    }
    -- 修改线的粗细比如说字母下划线的粗细、还有分隔符的渲染
    config.underline_thickness = "150%"

    -------------------- 颜色配置 --------------------
    config.color_schemes = {
        ["custom_catppuccin"] = require("palettes").catppuccin_mocha,
    }
    -- config.color_scheme = "Catppuccin Mocha"
    config.color_scheme = 'custom_catppuccin'

    -------------------- 窗口样式 --------------------
    local utils = require("utils")
    if utils.is_linux() then
        config.window_decorations = "NONE"
    elseif utils.is_macos() then
        config.window_decorations = "RESIZE" -- macOS needs title bar for window management
    elseif utils.is_windows() then
        config.window_decorations = "RESIZE"
    end

    --------------------- tab 栏 ---------------------
    config.use_fancy_tab_bar = false
    config.enable_tab_bar = true
    config.show_tab_index_in_tab_bar = false
    config.hide_tab_bar_if_only_one_tab = false
    config.tab_max_width = 32
    config.show_new_tab_button_in_tab_bar = false
    config.bold_brightens_ansi_colors = "No"

    config.colors = {
        tab_bar = {
            background = require("palettes").palette.catppuccin_mocha.base,
        }
    }

    --------------------- pane美化 -------------------
    config.inactive_pane_hsb = {
        saturation = 0.9,
        brightness = 0.618,
    }

    ------------------ 光标样式 ---------------------
    config.default_cursor_style = "BlinkingBlock"
    config.cursor_blink_ease_in = "EaseOut"
    config.cursor_blink_ease_out = "EaseOut"
    config.cursor_blink_rate = 618

    if utils.is_linux() or utils.is_macos() then
        config.window_background_opacity = 0.85
    end
end

return M
