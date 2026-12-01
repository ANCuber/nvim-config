local map = vim.keymap.set
local silent = { silent = true }

-- General
map("i", "jk", "<ESC>")
map("n", "<TAB>", "i<TAB>")

-- Open a terminal at the bottom of the window
map("n", "<leader>t", ":belowright 12split | terminal<CR>i", silent)

-- Move by visual lines instead of actual lines
map({ "n", "v" }, "j", "gj", silent)
map({ "n", "v" }, "k", "gk", silent)
map({ "n", "v" }, "J", "j", silent)
map({ "n", "v" }, "K", "k", silent)

-- :noh unhighlight searched word
map("n", "<leader>us", ":noh<CR>")

-- Switch to left or right buffer
map("n", "<leader>l", ":bnext<CR>", silent)
map("n", "<leader>h", ":bprevious<CR>", silent)

-- Neotree tab control
map("n", "<leader>e", ":Neotree reveal toggle<CR>", silent)

-- Switch windows
map("n", "<leader>p", "<C-w>W", silent)
map("n", "<leader>r", "<C-w>w", silent)

-- Quit
map("n", "<leader>qt", function()
    vim.cmd("Neotree close")
    vim.cmd("q")
end, silent)

-- Normal mode as in terminal
map("t", "<Esc>", "<C-\\><C-n>", silent)
