-- Compile and Run Codes <F5>

-- Terminal command per filetype. `file` and `name` (file without extension) are already
-- quoted for the shell, so names with spaces work. Commands run in the file's directory.
local commands = {
    cpp = function(file, name)
        return "g++ -Wall -Wextra -Wshadow " .. file .. " -o " .. name .. " && echo ----Compiled---- && ./" .. name
    end,
    c = function(file, name)
        return "gcc -Wall -Wextra -Wshadow " .. file .. " -o " .. name .. " && echo ----Compiled---- && ./" .. name
    end,
    python = function(file)
        return "echo ----Running---- && python3 " .. file
    end,
    tex = function(file)
        return "xelatex " .. file
    end,
    typst = function(file)
        return "typst compile " .. file
    end,
}
commands.plaintex = commands.tex

vim.keymap.set("n", "<F5>", function()
    local command = commands[vim.bo.filetype]
    if not command then
        return
    end

    -- Save first; if that fails (read-only file, no file name, ...) say why and don't run
    local ok, err = pcall(vim.cmd, "w")
    if not ok then
        local reason = tostring(err):gsub("^.-(E%d+:)", "%1")
        vim.api.nvim_echo({ { "Not run: " .. reason } }, true, { err = true })
        return
    end

    vim.cmd("cd %:p:h") -- Set the working directory to the directory of the current file

    local file = vim.fn.shellescape(vim.fn.expand("%:t"))
    local name = vim.fn.shellescape(vim.fn.expand("%:t:r"))

    vim.cmd("belowright 12new") -- same height as the <leader>t terminal
    vim.fn.jobstart(command(file, name), { term = true })

    vim.defer_fn(function()
        vim.cmd("startinsert")
    end, 100) -- 100ms delay to ensure the terminal is ready
end, { silent = true })
