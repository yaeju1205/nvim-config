vim.plugin.namespace("yaeju-lsp", function()
    vim.lsp.inlay_hint.enable(true)

    -- Disable inlay hints for clangd buffers
    vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
            local client = vim.lsp.get_client_by_id(args.data.client_id)

            -- Only the elc server runs on .elc files (highlighted as C only)
            if client and client.name ~= "elc" and vim.api.nvim_buf_get_name(args.buf):match("%.elc$") then
                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(args.buf) then
                        vim.lsp.buf_detach_client(args.buf, client.id)
                    end
                end)
                return
            end

            if client and client.name == "clangd" then
                vim.lsp.inlay_hint.enable(false, { bufnr = args.buf })
            end
        end,
    })

    vim.lsp.servers = {
        "arduino_language_server",
        "clangd",
        "lua_ls",
        "rust_analyzer",
        -- "tsgo",
        -- "koka",
        "eslint",
        "luau-lsp",
        "gopls",
        "perlnavigator",
        "qmlls",
        "zls",
        "elc",
    }

    vim.plugin.install("mason-org/mason.nvim")(function()
        require("mason").setup()
    end)

    vim.plugin.install("neovim/nvim-lspconfig")(function()
        vim.lsp.enable(vim.lsp.servers)
    end)
end)
