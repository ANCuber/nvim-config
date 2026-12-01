-- Live Typst preview in the browser.
-- (Typst syntax highlighting itself is built into Neovim, so no extra plugin is needed for it.)
return {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    version = "1.*",
    opts = {
        -- Use the tinymist installed through Mason (the same one the LSP uses)
        -- instead of letting the plugin download a second copy
        dependencies_bin = {
            tinymist = vim.fn.stdpath("data") .. "/mason/bin/tinymist",
        },
    },
    -- Only mapped in Typst buffers, so <leader>t (terminal) stays instant everywhere else
    keys = {
        { "<leader>tp", "<cmd>TypstPreview<CR>", ft = "typst", desc = "Typst preview: start" },
        { "<leader>ts", "<cmd>TypstPreviewStop<CR>", ft = "typst", desc = "Typst preview: stop" },
    },
}
