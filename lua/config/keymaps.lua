local map = vim.keymap.set
local silent = { silent = true }

-- General
map("i", "jk", "<ESC>")

-- Open a terminal at the bottom of the window
map("n", "<leader>t", function()
    if vim.bo.filetype == "neo-tree" then
        return -- it would open squeezed into the tree's narrow column
    end
    vim.cmd("belowright 12split | terminal")
    vim.cmd("startinsert")
end, silent)

-- j/k move by visual (wrapped) lines; gj/gk take over moving by actual lines.
-- These are non-recursive, so swapping them does not loop.
map({ "n", "v" }, "j", "gj", silent)
map({ "n", "v" }, "k", "gk", silent)
map({ "n", "v" }, "gj", "j", silent)
map({ "n", "v" }, "gk", "k", silent)

-- :noh unhighlight searched word
map("n", "<leader>us", ":noh<CR>")

-- <leader>l / <leader>h (next / previous tab) and <leader>q (close) are in buffer-control.lua

-- Neotree tab control
map("n", "<leader>e", ":Neotree reveal toggle<CR>", silent)

-- Switch windows
map("n", "<leader>p", "<C-w>W", silent)
map("n", "<leader>r", "<C-w>w", silent)

-- Normal mode as in terminal
map("t", "<Esc>", "<C-\\><C-n>", silent)
