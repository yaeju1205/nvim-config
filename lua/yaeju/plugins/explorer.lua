vim.plugin.namespace("yaeju-explorer", function()
    vim.plugin.install_sync("stevearc/oil.nvim") do
        local oil = require("oil")

        -- the folders under dir by fzf; the one picked opens in oil
        local function jump(dir)
            local exclude = ""

            for _, file in pairs(vim.g.find_ignore_files) do
                exclude = exclude .. " --exclude " .. file
            end

            require("fzf-lua").fzf_exec("fd --type d --hidden --follow --color=never" .. exclude, {
                cwd = dir,
                prompt = vim.fn.fnamemodify(dir, ":~") .. "> ",
                actions = {
                    ["default"] = function(selected)
                        if selected[1] then
                            oil.open(vim.fs.joinpath(dir, selected[1]))
                        end
                    end,
                },
            })
        end

        oil.setup({
            view_options = {
                is_always_hidden = function(name)
                    for _, file in pairs(vim.g.find_ignore_files) do
                        if name == file then
                            return true
                        end
                    end
                end,
                show_hidden = true,
            },
            -- the folder shown, as a shell prompt would
            win_options = {
                winbar = "%{v:lua.vim.fn.fnamemodify(v:lua.require('oil').get_current_dir(), ':~')}",
            },
            keymaps = {
                ["<esc>"] = { "actions.close", mode = "n" },
                ["t"] = { "actions.open_terminal", mode = "n", desc = "A terminal in this folder" },
                ["<C-f>"] = {
                    function()
                        jump(oil.get_current_dir())
                    end,
                    mode = "n",
                    desc = "Jump to a folder under this one",
                },
            },
            float = {
                padding = 2,
                border = vim.g.border_style,
                win_options = {
                    winhighlight = "NormalFloat:Normal,FloatBorder:Normal",
                    winblend = 0,
                },
            },
        })

        vim.api.nvim_create_user_command(
            "Ex",
            "Oil",
            { desc = "oil.nvim: Open expolorer" }
        )

        -- moving in oil moves the tab's folder too, like cd in a shell; a float is only a look
        vim.api.nvim_create_autocmd("BufEnter", {
            pattern = "oil://*",
            callback = function()
                local dir = oil.get_current_dir()

                if dir and vim.api.nvim_win_get_config(0).relative == "" then
                    vim.cmd.tcd(vim.fn.fnameescape(dir))
                end
            end,
        })

        vim.keymap.set("n", "<leader>fj", function()
            jump(vim.fn.getcwd())
        end, { desc = "FZF Jump to a folder" })

        vim.keymap.set(
            "n",
            "<leader>e",
            oil.open,
            { desc = "oil.nvim: Open float expolorer" }
        )
    end
end)
