-- each tab has its own folder (:tcd), so terminals, searches and the explorer of a tab
-- work in its project
vim.plugin.namespace("yaeju-cwd", function()
    local project = require("yaeju.project")

    vim.keymap.set("n", "<leader>p", function()
        require("fzf-lua").fzf_exec(project.list(), {
            prompt = "Project> ",
            actions = {
                ["default"] = function(selected)
                    if selected[1] then
                        project.open(vim.g.project_directory .. "/" .. selected[1])
                    end
                end,
            },
        })
    end, { desc = "Project: open in a tab" })

    -- the folder of what is in the window: the explorer's folder, a terminal's, or the project
    -- of the file (.git or Makefile above it), else the file's own folder
    local function here()
        local buf = vim.api.nvim_get_current_buf()

        if vim.bo[buf].filetype == "oil" then
            return require("oil").get_current_dir()
        end

        if vim.bo[buf].buftype == "terminal" then
            local pid = vim.b[buf].terminal_job_pid

            return pid and vim.uv.fs_readlink("/proc/" .. pid .. "/cwd") or nil
        end

        local file = vim.api.nvim_buf_get_name(buf)

        if file == "" then
            return nil
        end

        return vim.fs.root(buf, { ".git", "Makefile" }) or vim.fs.dirname(file)
    end

    vim.keymap.set("n", "<leader>.", function()
        local dir = here()

        if not dir then
            vim.notify("cwd: no folder here", vim.log.levels.WARN)

            return
        end

        vim.cmd.tcd(vim.fn.fnameescape(dir))
        vim.notify("cwd: " .. vim.fn.fnamemodify(dir, ":~"))
    end, { desc = "Project: this tab's folder from here" })
end)
