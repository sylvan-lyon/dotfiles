return {
    {
        "nvim-mini/mini.move",
        keys = {
            { "H", mode = { "v" } },
            { "J", mode = { "v" } },
            { "K", mode = { "v" } },
            { "L", mode = { "v" } },
        },
        config = function()
            require("plugins.config.mini")
        end
    },
}
