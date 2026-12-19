vim.plugin.namespace("yaeju-terminal", function()
    vim.plugin.install("akinsho/toggleterm.nvim")(function()
        require("toggleterm").setup({
            open_mapping = [[<c-\>]],
            -- the whole screen, as a tab of its own; toggling goes back to the tab before
            direction = "tab",
            -- a terminal opened again follows the tab's folder (:tcd)
            autochdir = true,
        })

        -- the terminal keys from toggleterm's README, in its terminals only; a plain
        -- :terminal keeps Esc for the program in it, as Claude Code needs
        vim.api.nvim_create_autocmd("TermOpen", {
            pattern = "term://*toggleterm#*",
            callback = function(args)
                local opts = { buffer = args.buf }

                vim.keymap.set("t", "<esc>", [[<C-\><C-n>]], opts)
                vim.keymap.set("t", "jk", [[<C-\><C-n>]], opts)
                vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
                vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
                vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], opts)
                vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], opts)
                vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
            end,
        })
    end)
end)
