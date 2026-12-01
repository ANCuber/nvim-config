return {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    version = "*", -- Use the latest version
    opts = {
        options = {
            diagnostics = "nvim_lsp",
            show_close_icon = false,
            enforce_regular_tabs = true, -- ensures uniform tab width
            tab_size = 16,
        },
    },
}
