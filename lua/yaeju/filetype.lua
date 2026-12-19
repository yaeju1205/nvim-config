vim.filetype.add({
    extension = {
        cxx = "cpp",
        x   = "cpp",
        tpp = "cpp",
        txx = "cpp",
        elc = "elc",
    },
})

-- elc's syntax, from `make install` in elc, so it updates with elc
if vim.fn.isdirectory("/usr/local/share/elc/vim") == 1 then
    vim.opt.runtimepath:append("/usr/local/share/elc/vim")
end
