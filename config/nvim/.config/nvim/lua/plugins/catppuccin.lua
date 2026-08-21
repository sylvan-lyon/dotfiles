return {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
        require("catppuccin").setup({
            flavour = "auto",
            background = {
                light = "latte",
                dark = "mocha",
            },
            transparent_background = true,
            float = {
                transparent = true,
                solid = true,
            },
            dim_inactive = {
                enabled = false,   -- dims the background color of inactive window
                shade = "dark",
                percentage = 0.15, -- percentage of the shade to apply to the inactive window
            },
            no_bold = false,
            no_italic = false,
            no_underline = false,
            styles = {                   -- Handles the styles of general hi groups (see `:h highlight-args`):
                comments = { "italic" }, -- Change the style of comments
                conditionals = { "italic" },
                loops = {},
                functions = { "bold" },
                keywords = { "italic" },
                strings = {},
                variables = {},
                numbers = {},
                booleans = {},
                properties = {},
                types = { "bold" },
                operators = {},
                -- miscs = {}, -- Uncomment to turn off hard-coded styles
            },
            custom_highlights = function(colors)
                return {
                    -- fold text
                    Folded = { fg = colors.rosewater, style = { "bold" } },
                    FoldColumn = { fg = colors.rosewater, style = { "bold", "undercurl" } },

                    -- flash.nvim labels
                    FlashLabel = { fg = colors.mantle, bg = colors.lavender },
                }
            end,
            auto_integrations = true,
            integrations = {
                rainbow_delimiters = true, -- somehow auto integrations dosen't work well
            }
        })
        vim.cmd([[colorscheme catppuccin-nvim]])
    end,
}
