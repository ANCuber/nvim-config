return {
    "nvim-treesitter/nvim-treesitter",
    branch = "master", -- the `configs` API below only exists on master, not on the new default branch
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter.configs").setup({
            ensure_installed = { "c", "cpp", "lua", "python", "markdown", "markdown_inline" },
            highlight = { enable = true },
            indent = { enable = true }, -- auto indent after brackets
        })
    end,
}
