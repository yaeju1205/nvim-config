return {
    cmd = { 'koka', '--language-server', "--lsstdio" },
    filetypes = { 'koka' },
    root_markers = { '.git' },
    on_attach = function(client, bufnr)
        client.server_capabilities.semanticTokensProvider = nil
    end,
}
