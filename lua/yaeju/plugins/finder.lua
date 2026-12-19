vim.plugin.namespace("yaeju-finder", function()
    local fd_ignore_opt = " "
    local find_ignore_opt = " "

    for _, file in pairs(vim.g.find_ignore_files) do
        fd_ignore_opt = fd_ignore_opt .. "--exclude " .. file .. " "
        find_ignore_opt = find_ignore_opt .. "-not -path '*/" .. file .. "/*' "
    end

    vim.plugin.install("ibhagwan/fzf-lua")(function()
        local winopts = {
            -- float 없이 새 탭에 전체 화면으로 열기
            -- ("enew" 는 fzf 터미널 버퍼가 jumplist 에 남아 <C-o> 가 꼬임)
            split = "tabnew",
            preview = {
                hidden = false,
                border = vim.g.border_style,
                delay = 5,
                title_pos = "left",
                layout = "horizontal",
                winopts = {
                    number = true,
                    relativenumber = false,
                    cursorline = true,
                    cursorlineopt = "both",
                    cursorcolumn = false,
                    signcolumn = "no",
                    list = true,
                    foldenable = false,
                    foldmethod = "manual",
                    scrolloff = 0,
                    winblend = 0,
                }
            }
        }

        local fzf_lua = require("fzf-lua")
        -- the only setup of fzf-lua: a second one starts again from the defaults. The colors
        -- name highlight groups, read each time a picker opens, so the theme may load later
        fzf_lua.setup({
            winopts = winopts,
            fzf_colors = {
                ["fg"] = { "fg", "Normal" },
                ["bg"] = "-1",
                ["hl"] = { "fg", "Keyword" },
                ["fg+"] = { "fg", "Normal" },
                ["bg+"] = { "bg", "Visual" },
                ["hl+"] = { "fg", "Function" },
                ["pointer"] = { "fg", "Identifier" },
                ["info"] = { "fg", "Comment" },
                ["prompt"] = { "fg", "Keyword" },
                ["marker"] = { "fg", "String" },
            },
            diagnostics = {
                multiline = true,
            }
        })


        vim.keymap.set("n", "<leader>fg", fzf_lua.live_grep, { desc = "FZF Live Grep" })
        vim.keymap.set("n", "<leader>ff", function()
            fzf_lua.files({
                winopts = winopts,
                fd_opts = string.gsub(
                    "--color=never --type f --hidden --follow"
                    .. fd_ignore_opt,
                    "\n",
                    ""
                ),
                find_opts = string.gsub(
                    "-type f" .. find_ignore_opt,
                    "\n",
                    ""
                ),
            })
        end, { desc = "FZF Files" })
        -- the open buffers, terminals too by their title; ctrl-x closes the one picked
        vim.keymap.set("n", "<leader>fo", fzf_lua.buffers, { desc = "FZF Open Buffers" })
        vim.keymap.set("n", "<leader>ft", fzf_lua.tabs, { desc = "FZF Tabs" })
        vim.keymap.set('n', '<leader>fb', fzf_lua.diagnostics_document, { desc = "Buffer Diagnostics" })
        vim.keymap.set('n', '<leader>fd', fzf_lua.diagnostics_workspace, { desc = "Workspace Diagnostics" })
    end)
end)
