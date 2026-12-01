-- Load a template into the current buffer <F12>

-- Templates live in the `templates/` folder of this config.
-- `line` is where the cursor lands before a new line is opened below it;
-- keep it in sync when editing the template.
local template_dir = vim.fn.stdpath("config") .. "/templates/"
local templates = {
    cpp = { file = "competitive.cpp", line = 6 },
    c = { file = "main.c", line = 3 },
    tex = { file = "lab-report.tex" },
    plaintex = { file = "lab-report.tex" },
    typst = { file = "homework.typ" },
}

vim.keymap.set("n", "<F12>", function()
    local template = templates[vim.bo.filetype]
    if not template then
        return
    end

    vim.cmd("r " .. vim.fn.fnameescape(template_dir .. template.file))
    vim.cmd("normal! ggdd")
    if template.line then
        vim.cmd(tostring(template.line))
        vim.api.nvim_feedkeys("o", "n", false)
    end
end, { silent = true })
