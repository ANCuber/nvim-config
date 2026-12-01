-- vim options
-- (syntax, autoindent, smarttab, ruler, hlsearch, incsearch, showcmd, wrap
-- and wrapscan are already on by default in Neovim)
local opt = vim.opt

-- Basics
opt.mouse = "a"
opt.expandtab = true
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.number = true
opt.relativenumber = true
opt.cursorline = true

-- Search
opt.ignorecase = true
opt.smartcase = true

-- Wrapping
opt.linebreak = true

-- Scrolling
opt.scrolloff = 5
