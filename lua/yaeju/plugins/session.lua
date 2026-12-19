-- every tab and its folder is kept on quitting; nvim opened bare (as kitty does) starts by
-- picking a session to go on with or a project folder to start in, Esc for neither
-- terminals are left out: a shell or a picker would come back as a dead buffer
vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,localoptions"

vim.plugin.namespace("yaeju-session", function()
    vim.plugin.install("rmagatti/auto-session", {
        requires = {
            { origin = "ibhagwan/fzf-lua" },
        },
    })(function()
        require("auto-session").setup({
            auto_save = true,
            -- kitty opens nvim in ~ each time, so restoring by folder would always be ~'s;
            -- the picker below asks instead
            auto_restore = false,
            session_lens = {
                picker = "fzf",
            },
        })

        -- sessions first, then the folders of ~/Projects; a line names what it opens
        local function start()
            local lib = require("auto-session.lib")
            local project = require("yaeju.project")
            local open = {}
            local lines = {}

            for _, session in ipairs(lib.get_session_list(require("auto-session").get_root_dir())) do
                local line = "session  " .. session.display_name

                open[line] = function()
                    vim.cmd("AutoSession restore " .. vim.fn.fnameescape(session.session_name))
                end
                table.insert(lines, line)
            end

            for _, name in ipairs(project.list()) do
                local line = "folder   " .. name

                open[line] = function()
                    project.open(vim.g.project_directory .. "/" .. name)
                end
                table.insert(lines, line)
            end

            require("fzf-lua").fzf_exec(lines, {
                prompt = "Start> ",
                actions = {
                    ["default"] = function(selected)
                        if selected[1] and open[selected[1]] then
                            open[selected[1]]()
                        end
                    end,
                },
            })
        end

        -- this runs once the plugin is loaded, which may be after VimEnter
        local function pick()
            local empty = vim.api.nvim_buf_get_name(0) == "" and not vim.bo.modified

            if vim.fn.argc() == 0 and empty then
                start()
            end
        end

        if vim.v.vim_did_enter == 1 then
            vim.schedule(pick)
        else
            vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = pick })
        end
    end)
end)
