return {
    -- Never start clangd for .elc files (they use the c filetype for highlighting only)
    root_dir = function(bufnr, on_dir)
        local name = vim.api.nvim_buf_get_name(bufnr)
        if name:match("%.elc$") then
            return
        end
        on_dir(vim.fs.root(bufnr, {
            ".clangd",
            ".clang-tidy",
            ".clang-format",
            "compile_commands.json",
            "compile_flags.txt",
            "configure.ac",
            ".git",
        }))
    end,
}
