vim.plugin.namespace("yaeju-theme", function()
    -- vim.plugin.disable_namespace("yaeju-theme-blossom")
    vim.plugin.namespace("yaeju-theme-blossom", function()
        vim.plugin.install("yaeju1205/blossom.vim")(function()
            vim.cmd.colorscheme("blossom")
        end)

        vim.plugin.install("yaeju1205/transparent.nvim")(function()
            require("transparent").setup({
                groups = {
                    "Normal",
                    "Comment",
                },
            })
        end)
    end)

    vim.plugin.disable_namespace("yaeju-theme-koda")
    vim.plugin.namespace("yaeju-theme-koda", function()
        vim.plugin.install("oskarnurm/koda.nvim")(function()
            vim.cmd.colorscheme("koda")
        end)
    end)
end)
