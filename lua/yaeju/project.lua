-- one tab is one project: a project opens in a tab of its own folder (:tcd)
local M = {}

-- a tab with only an empty buffer can take the project itself, else a new tab does
local function is_empty_tab()
    local wins = vim.api.nvim_tabpage_list_wins(0)

    if #wins ~= 1 then
        return false
    end

    local buf = vim.api.nvim_win_get_buf(wins[1])

    return vim.api.nvim_buf_get_name(buf) == "" and not vim.bo[buf].modified
        and vim.api.nvim_buf_line_count(buf) <= 1 and vim.bo[buf].buftype == ""
end

function M.open(dir)
    if not is_empty_tab() then
        vim.cmd.tabnew()
    end

    vim.cmd.tcd(vim.fn.fnameescape(dir))
    require("oil").open(dir)
end

-- the folders of vim.g.project_directory
function M.list()
    local out = {}

    for name, kind in vim.fs.dir(vim.g.project_directory) do
        if kind == "directory" and not name:match("^%.") then
            table.insert(out, name)
        end
    end

    table.sort(out)

    return out
end

return M
