-- The one place that highlights TODO / FIXME / NOTE in comments, for every filetype
return {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    event = { "BufReadPost", "BufNewFile" },
    pin = true,
    -- Pinned so `:Lazy update` skips this plugin. The workaround in `config` below calls
    -- plugin internals (highlight.invalidate / highlight.state) that an update could rename
    -- or remove, which would bring back the missing TODO highlight on first open in
    -- Typst/LaTeX. To update: remove this line, run `:Lazy update todo-comments.nvim`, check
    -- that TODO still shows when a .typ file is first opened, then pin again.
    opts = {
        signs = false,
        merge_keywords = false, -- only the keywords listed here
        keywords = {
            TODO = { color = "todo" },
            FIXME = { color = "fixme" },
            NOTE = { color = "note" },
        },
        colors = {
            todo = { "#ffc777" }, -- yellow
            fixme = { "#ff757f" }, -- red
            note = { "#82aaff" }, -- blue
        },
        gui_style = { bg = "NONE" },
        highlight = {
            multiline = false,
            keyword = "bg", -- coloured block on the keyword only
            after = "",
            -- No colon needed after the keyword. The match must start at the keyword itself
            -- (no leading `.*`), or comments starting in column 1 are missed in Typst/LaTeX.
            pattern = [[<(KEYWORDS)>]],
        },
        search = { pattern = [[\b(KEYWORDS)\b]] }, -- same no-colon rule for :TodoQuickFix / :TodoTelescope
    },
    config = function(_, opts)
        require("todo-comments").setup(opts)

        -- Workaround: filetypes without treesitter (Typst, LaTeX, ...) are scanned before
        -- their syntax is ready, so nothing is recognised as a comment yet. Scan again once
        -- it is. This uses plugin internals, so it switches itself off if they ever change.
        local highlight = require("todo-comments.highlight")
        if type(highlight.invalidate) ~= "function" or type(highlight.state) ~= "table" then
            return
        end
        vim.api.nvim_create_autocmd({ "Syntax", "BufWinEnter" }, {
            callback = function(args)
                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(args.buf) and highlight.state[args.buf] then
                        highlight.invalidate(args.buf, 0, -1)
                    end
                end)
            end,
        })
    end,
}
