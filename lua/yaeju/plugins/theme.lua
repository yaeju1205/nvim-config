vim.plugin.namespace("yaeju-theme", function()
    vim.plugin.disable_namespace("yaeju-theme-blossom")
    vim.plugin.namespace("yaeju-theme-blossom", function()
        vim.plugin.install("yaeju1205/blossom.vim")(function()
            vim.cmd.colorscheme("blossom")
        end)

        vim.plugin.install("yaeju1205/transparent.nvim")(function()
            -- the bars too: with a bg of their own they float over the see-through window
            require("transparent").setup({
                groups = {
                    "Normal",
                    "Comment",
                    "StatusLine",
                    "StatusLineNC",
                    "TabLine",
                    "TabLineFill",
                    "TabLineSel",
                },
            })

            -- the tab in use is told by its weight, as no bar has a bg
            local function bold_tab()
                vim.api.nvim_set_hl(0, "TabLineSel", vim.tbl_extend("force",
                    vim.api.nvim_get_hl(0, { name = "TabLineSel", link = false }), { bold = true }))
            end

            bold_tab()
            vim.api.nvim_create_autocmd("ColorScheme", { callback = bold_tab })
        end)
    end)

    vim.plugin.disable_namespace("yaeju-theme-koda")
    vim.plugin.namespace("yaeju-theme-koda", function()
        vim.plugin.install("oskarnurm/koda.nvim")(function()
            vim.cmd.colorscheme("koda")
        end)
    end)

    vim.cmd.colorscheme("koehler")
end)
