-- Load a template into the current buffer <F12>

-- `line` is where the cursor lands before a new line is opened below it
local templates = {
    cpp = { file = "~/Documents/Defaults/Cpp/default.cpp", line = 6 },
    c = { file = "~/Documents/Defaults/C/default.c", line = 3 },
    tex = { file = "~/Documents/Defaults/Latex/default.tex" },
    plaintex = { file = "~/Documents/Defaults/Latex/default.tex" },
    typst = { file = "~/Documents/Defaults/Typst/default.typ" },
}

vim.keymap.set("n", "<F12>", function()
    local template = templates[vim.bo.filetype]
    if not template then
        return
    end

    vim.cmd("r " .. template.file)
    vim.cmd("normal! ggdd")
    if template.line then
        vim.cmd(tostring(template.line))
        vim.api.nvim_feedkeys("o", "n", false)
    end
end, { silent = true })
