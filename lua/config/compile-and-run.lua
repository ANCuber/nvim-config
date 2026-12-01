-- Compile and Run Codes <F5>

-- Terminal command per filetype
local commands = {
    cpp = "g++-16 -Wall -Wextra -Wshadow %:r.cpp -o %:r && echo ----Compiled---- && ./%:r",
    c = "gcc -Wall -Wextra -Wshadow %:r.c -o %:r && echo ----Compiled---- && ./%:r",
    python = "echo ----Running---- && python3 %",
    tex = "xelatex %",
    plaintex = "xelatex %",
    typst = "typst compile %",
}

vim.keymap.set("n", "<F5>", function()
    local command = commands[vim.bo.filetype]
    if not command then
        return
    end

    vim.cmd("w")
    vim.cmd("cd %:p:h") -- Set the working directory to the directory of the current file
    vim.cmd("belowright 12split term://" .. command) -- same height as the <leader>t terminal

    vim.defer_fn(function()
        vim.cmd("startinsert")
    end, 100) -- 100ms delay to ensure the terminal is ready
end, { silent = true })
