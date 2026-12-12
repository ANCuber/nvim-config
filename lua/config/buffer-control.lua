-- Buffer controlling: <leader>l / <leader>h switch tabs, <leader>q closes whatever the cursor is in
--
-- A "tab" here is a file shown in the bufferline, not a terminal or neo-tree.
--
-- In a tab:
--   * unsaved                       -> refuses with an error, nothing is touched
--   * a terminal is running a program -> refuses with an error, nothing is touched
--   * otherwise all terminals are closed, then:
--       - other tabs remain -> jumps to the tab used before this one; windows keep their layout
--       - last tab          -> replaced by a full-screen neo-tree (pick a file, or <leader>q to quit)
-- In a terminal: closes that terminal (even if a program is running) and returns to the tab.
-- In neo-tree:   closes the sidebar; on the full-screen tree it quits Neovim.
-- Anywhere else (help, quickfix, plugin windows): does nothing.

local function is_tab(buf)
    return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
end

local function is_terminal(buf)
    return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal"
end

local function is_neo_tree(buf)
    return vim.bo[buf].filetype == "neo-tree"
end

local function show_error(msg)
    vim.api.nvim_echo({ { msg } }, true, { err = true })
end

local function quit_neovim()
    local ok, err = pcall(vim.cmd, "qa")
    if not ok then
        show_error(tostring(err))
    end
end

local function terminals()
    return vim.tbl_filter(is_terminal, vim.api.nvim_list_bufs())
end

-- Is a program still running in this terminal?
local function terminal_is_busy(buf)
    local job = vim.b[buf].terminal_job_id
    if not job or vim.fn.jobwait({ job }, 0)[1] ~= -1 then
        return false -- the process has already exited
    end

    -- A terminal started for one command (<F5>) is busy for as long as that command lives
    local is_shell = vim.api.nvim_buf_get_name(buf):sub(-#vim.o.shell - 1) == ":" .. vim.o.shell
    if not is_shell then
        return true
    end

    -- An interactive shell (<leader>t) is idle when it is itself in the foreground of its
    -- terminal, i.e. sitting at the prompt
    local out = vim.fn.system({ "ps", "-o", "pgid=,tpgid=", "-p", tostring(vim.b[buf].terminal_job_pid) })
    local pgid, tpgid = out:match("(%d+)%s+(%d+)")
    return not (pgid and pgid == tpgid)
end

-- The tab to show after `closing` is gone: the one used just before it in this window,
-- otherwise the most recently used of the remaining tabs
local function next_tab(closing)
    local alternate = vim.fn.bufnr("#")
    if alternate ~= closing and is_tab(alternate) then
        return alternate
    end

    local best, best_used
    for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if info.bufnr ~= closing and is_tab(info.bufnr) and (not best or info.lastused > best_used) then
            best, best_used = info.bufnr, info.lastused
        end
    end
    return best
end

-- A window in the current tab page whose buffer satisfies `predicate`, preferring the
-- window the cursor was in last
local function find_window(predicate)
    local previous = vim.fn.win_getid(vim.fn.winnr("#"))
    if previous ~= 0 and predicate(vim.api.nvim_win_get_buf(previous)) then
        return previous
    end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if predicate(vim.api.nvim_win_get_buf(win)) then
            return win
        end
    end
end

local function close_tab(buf)
    if vim.bo[buf].modified then
        show_error("E37: No write since last change (save with :w first)")
        return
    end
    for _, term in ipairs(terminals()) do
        if terminal_is_busy(term) then
            show_error("A program is still running in a terminal") -- kept short to avoid a hit-enter prompt
            return
        end
    end

    for _, term in ipairs(terminals()) do
        vim.api.nvim_buf_delete(term, { force = true }) -- also closes its window
    end

    local target = next_tab(buf)
    if target then
        -- Other tabs remain: put the next tab in every window showing this one, then drop it
        for _, win in ipairs(vim.fn.win_findbuf(buf)) do
            vim.api.nvim_win_set_buf(win, target)
        end
        vim.api.nvim_buf_delete(buf, {})
    else
        -- Last tab: replace it with a full-screen tree (closing the sidebar if it is open).
        -- Opened this way, picking a file replaces the tree with that file.
        local win = vim.api.nvim_get_current_win()
        for _, other in ipairs(vim.fn.win_findbuf(buf)) do
            if other ~= win then
                vim.api.nvim_win_close(other, true)
            end
        end
        if find_window(is_neo_tree) then
            vim.cmd("Neotree close")
            vim.api.nvim_set_current_win(win)
        end
        vim.cmd("Neotree position=current")
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, {})
        end
    end
end

local function close_terminal(buf)
    local win = vim.api.nvim_get_current_win()
    local tab_window = find_window(is_tab)
    local hidden_tab = next_tab(buf)

    if tab_window then
        -- The usual case: a split below a file. Go back to the file.
        vim.api.nvim_set_current_win(tab_window)
    elseif hidden_tab then
        -- The terminal sits in the main window: show a file there instead of closing it
        vim.api.nvim_win_set_buf(win, hidden_tab)
    elseif #vim.api.nvim_tabpage_list_wins(0) > 1 then
        -- No files open, but other windows are (e.g. the tree): just give them the space
        vim.api.nvim_win_close(win, true)
    else
        -- Nothing else is open at all
        vim.api.nvim_buf_delete(buf, { force = true })
        quit_neovim()
        return
    end
    vim.api.nvim_buf_delete(buf, { force = true }) -- closes any window still showing it
end

local function close_neo_tree()
    local other_window = find_window(function(buf)
        return not is_neo_tree(buf)
    end)
    if other_window then
        vim.cmd("Neotree close")
    else
        quit_neovim()
    end
end

-- <leader>l / <leader>h: next / previous tab, in bufferline order, wrapping around.
-- Terminals are skipped, and it does nothing outside a tab (terminal, neo-tree, help).
local function cycle_tab(step)
    local current = vim.api.nvim_get_current_buf()
    if not is_tab(current) then
        return
    end

    local tabs = vim.tbl_filter(is_tab, vim.api.nvim_list_bufs())
    for i, buf in ipairs(tabs) do
        if buf == current then
            vim.api.nvim_set_current_buf(tabs[(i - 1 + step) % #tabs + 1])
            return
        end
    end
end

vim.keymap.set("n", "<leader>l", function() cycle_tab(1) end, { silent = true })
vim.keymap.set("n", "<leader>h", function() cycle_tab(-1) end, { silent = true })

vim.keymap.set("n", "<leader>q", function()
    local buf = vim.api.nvim_get_current_buf()
    if is_neo_tree(buf) then
        close_neo_tree()
    elseif is_terminal(buf) then
        close_terminal(buf)
    elseif is_tab(buf) then
        close_tab(buf)
    end
end, { silent = true })
