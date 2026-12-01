-- Buffer controlling

-- Delete all buffers
local function kill_all_buffers()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
            vim.api.nvim_buf_delete(buf, { force = true })
        end
    end
end

-- Run `cmd` ("w" to save, "e!" to discard changes), then close the current file.
-- In neo-tree it just closes the tree. Closing the last file also quits its window.
local function close_file(cmd)
    if vim.bo.filetype == "neo-tree" then
        vim.cmd("Neotree close")
        return
    end

    vim.cmd(cmd)

    local buffer_count = #vim.tbl_filter(function(buf)
        return vim.fn.buflisted(buf) == 1
    end, vim.api.nvim_list_bufs())

    if buffer_count == 1 then
        vim.cmd("Neotree reveal")
        vim.cmd("wincmd p")
        vim.cmd("q")
        kill_all_buffers()
    else
        vim.cmd("bprevious")
        vim.cmd("bd #")
    end
end

-- Use these keymaps in buffers only for security
-- Save and close files
vim.keymap.set("n", "<leader>wq", function() close_file("w") end, { silent = true })

-- Discard changes and close files (turned off for now)
-- vim.keymap.set("n", "<leader>dq", function() close_file("e!") end, { silent = true })
