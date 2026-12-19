-- every tab and its folder is kept on quitting; nvim opened bare (as kitty does) starts by
-- picking a session, Esc for a new one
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

        -- this runs once the plugin is loaded, which may be after VimEnter
        local function pick()
            local empty = vim.api.nvim_buf_get_name(0) == "" and not vim.bo.modified

            if vim.fn.argc() == 0 and empty then
                vim.cmd("AutoSession search")
            end
        end

        if vim.v.vim_did_enter == 1 then
            vim.schedule(pick)
        else
            vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = pick })
        end
    end)
end)
