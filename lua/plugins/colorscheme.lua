return {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        require("tokyonight").setup({
            transparent = true,
            styles = {
                sidebars = "transparent",
                floats = "transparent",
            },
            on_highlights = function(hl)
                -- Vim's built-in syntax (Typst, LaTeX, ...) must not style TODO on its own;
                -- todo-comments.lua does it for every filetype
                hl.Todo = { link = "Comment" }
            end,
        })
        vim.cmd.colorscheme("tokyonight")
    end,
}
