-- elcs from `make install` in elc; the elc repo's .nvim.lua points this at its own build
return {
    cmd = { "elcs" },
    filetypes = { "elc" },
    root_markers = { "compile_flags.txt", ".git" },
}
