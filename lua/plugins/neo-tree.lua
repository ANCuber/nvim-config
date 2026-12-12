return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
    },
    opts = {
        window = {
            position = "left",
            width = 26,
        },
        filesystem = {
            -- `vim some/dir`: show the tree full-screen in that window instead of a sidebar
            -- next to an empty buffer. Picking a file then replaces the tree with it.
            hijack_netrw_behavior = "open_current",
        },
    },
    init = function()
        -- `vim` with no file: start on a full-screen tree as well, without the empty buffer
        local from_stdin = false
        vim.api.nvim_create_autocmd("StdinReadPre", {
            callback = function()
                from_stdin = true
            end,
        })
        vim.api.nvim_create_autocmd("VimEnter", {
            once = true,
            callback = function()
                local buf = vim.api.nvim_get_current_buf()
                local is_empty = vim.api.nvim_buf_get_name(buf) == ""
                    and vim.bo[buf].buftype == ""
                    and not vim.bo[buf].modified
                    and vim.api.nvim_buf_line_count(buf) == 1
                if vim.fn.argc() > 0 or from_stdin or not is_empty then
                    return
                end
                vim.bo[buf].bufhidden = "wipe" -- drop the empty buffer once the tree replaces it
                vim.cmd("Neotree position=current")
            end,
        })
    end,
}
