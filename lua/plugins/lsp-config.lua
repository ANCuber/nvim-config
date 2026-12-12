return {
    -- Completion, loaded when insert mode is first entered
    {
        "hrsh7th/nvim-cmp",
        event = "InsertEnter",
        dependencies = {
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            local cmp = require("cmp")
            cmp.setup({
                snippet = {
                    expand = function(args)
                        vim.snippet.expand(args.body)
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<Tab>"] = cmp.mapping.select_next_item(),
                    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                }),
                sources = {
                    { name = "nvim_lsp" },
                    { name = "buffer" },
                },
            })
        end,
    },

    -- Installer for language servers (:Mason)
    {
        "mason-org/mason.nvim",
        cmd = "Mason",
        opts = {},
    },

    -- LSP, loaded when the first file is opened
    {
        "mason-org/mason-lspconfig.nvim",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig", -- default settings for each server
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            vim.lsp.config("*", {
                capabilities = require("cmp_nvim_lsp").default_capabilities(),
            })

            -- Every server installed through Mason is started automatically
            require("mason-lspconfig").setup({
                ensure_installed = { "clangd", "pyright", "tinymist", "marksman" },
                automatic_enable = {
                    exclude = { "ts_ls" }, -- vtsls already handles JS/TS
                },
            })

            -- Squiggles and gutter signs only; the message pops up when the cursor rests on the line
            vim.diagnostic.config({
                virtual_text = false,
                underline = true,
                signs = true,
                update_in_insert = false,
                severity_sort = true,
                float = { border = "rounded" },
            })
            vim.o.updatetime = 300
            vim.api.nvim_create_autocmd("CursorHold", {
                callback = function()
                    vim.diagnostic.open_float(nil, { focus = false, scope = "line" })
                end,
            })

            -- LSP keys (normal mode, only in buffers with a language server)
            --   gd      go to definition          (set below)
            --   gh      hover documentation       (set below; K is taken by "move up")
            --   grn     rename symbol             (Neovim default)
            --   gra     code action / quick fix   (Neovim default, also in visual mode)
            --   grr     list references           (Neovim default)
            --   gri     go to implementation      (Neovim default)
            --   gO      symbols in this file      (Neovim default)
            --   ]d, [d  next / previous diagnostic (Neovim default)
            --   <C-w>d  show diagnostic under the cursor (Neovim default)
            --   <C-s>   signature help, in insert mode (Neovim default)
            --   <C-o>   jump back after gd        (Neovim default)
            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(args)
                    local opts = { buffer = args.buf }
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
                    vim.keymap.set("n", "gh", vim.lsp.buf.hover, opts)
                end,
            })
        end,
    },
}
