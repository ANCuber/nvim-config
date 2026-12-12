-- Renders Markdown inside the buffer (headings, code blocks, tables, checkboxes)
return {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = "markdown",
    opts = {
        -- Normal mode: the whole file is rendered. Insert mode: the whole file is raw.
        render_modes = { "n", "c", "t" },
        -- Keep the cursor line rendered too (set to true to show that one line raw)
        anti_conceal = { enabled = false },

        -- To have files open raw and render only after <leader>m, uncomment:
        enabled = false,
    },
    keys = {
        { "<leader>m", "<cmd>RenderMarkdown buf_toggle<CR>", ft = "markdown", desc = "Markdown: toggle rendering" },
    },
}
