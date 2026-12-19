vim.plugin.namespace("yaeju-compile", function()
    vim.g.compile_mode = {
        default_command = "make -k ",
        input_word_completion = true,
        bang_expansion = true,
    }

    vim.plugin.install("ej-shafran/compile-mode.nvim", {
        branch = "latest",
        requires = {
            { origin = "nvim-lua/plenary.nvim" },
        },
    })(function()
        vim.keymap.set("n", "<leader>cc", "<cmd>below Compile<CR>", { desc = "Compile" })
        vim.keymap.set("n", "<leader>cr", "<cmd>below Recompile<CR>", { desc = "Recompile" })
        vim.keymap.set("n", "]e", "<cmd>NextError<CR>", { desc = "Next Error" })
        vim.keymap.set("n", "[e", "<cmd>PrevError<CR>", { desc = "Prev Error" })
    end)
end)
