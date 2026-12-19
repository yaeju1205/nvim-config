vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { silent = true })
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { silent = true })
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { silent = true })
        vim.keymap.set("n", "gr", vim.lsp.buf.references, { silent = true })

        vim.keymap.set("n", "[d", function()
            vim.diagnostic.jump({count = -1, float = true})
        end)
        vim.keymap.set("n", "]d", function()
            vim.diagnostic.jump({count = 1, float = true})
        end)
        vim.keymap.set("n", "gl", vim.diagnostic.open_float)

        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { silent = true })
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action)
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function()
        vim.opt_local.formatoptions:remove({ "c", "r", "o" })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { 'luau' },
    callback = function()
        vim.treesitter.start()
    end
})

vim.api.nvim_create_autocmd("BufReadPre", {
    pattern = { "*.o" },
    callback = function()
        vim.opt_local.binary = true
    end,
})

vim.api.nvim_create_autocmd({ "BufReadPost" }, {
    pattern = { "*.o" },
    callback = function()
        if vim.opt_local.binary then
            vim.cmd([[%!xxd]])
            vim.opt_local.filetype = "xxd"
            vim.bo.modified = false
        end
    end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = {
        "*.rs",
        "*.go",
        "*.js", "*.ts", "*.jsx", "*.tsx",
    },
    callback = function()
        vim.lsp.buf.format({ async = false })
        vim.snippet.stop()
    end,
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    pattern = { "*.s", "*.S" },
    callback = function()
        vim.bo.filetype = "asm"
    end,
})

-- a file deleted or moved in oil takes its buffer along, so no buffer is left for a file
-- that is gone (saving it would bring the file back). Oil hands over a list, data.actions
vim.api.nvim_create_autocmd("User", {
    pattern = "OilActionsPost",
    callback = function(args)
        if args.data.err then
            return
        end

        local util = require("oil.util")

        for _, action in ipairs(args.data.actions or {}) do
            local _, path = util.parse_url(action.url or action.src_url or "")
            local buf = path and vim.fn.bufnr("^" .. vim.fn.escape(path, "\\/.*$^~[]") .. "$") or -1

            if buf > 0 and action.type == "delete" then
                pcall(vim.api.nvim_buf_delete, buf, { force = true })
            elseif buf > 0 and action.type == "move" then
                local _, dest = util.parse_url(action.dest_url)

                pcall(vim.api.nvim_buf_set_name, buf, dest)

                -- read it back from its new name, unless there are edits not yet saved
                if not vim.bo[buf].modified then
                    vim.api.nvim_buf_call(buf, function()
                        vim.cmd("silent! edit!")
                    end)
                end
            end
        end
    end,
})

-- a terminal buffer is named by the title its program sets (fish's folder, the command
-- running), so buffer lists show it instead of term://~//12345:/usr/bin/fish. The number
-- keeps two terminals with one title apart
local function name_terminal(buf)
    if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "terminal" then
        return
    end

    local name = "term://" .. (vim.b[buf].term_title or "terminal") .. " #" .. buf
    local old = vim.api.nvim_buf_get_name(buf)

    if old == name then
        return
    end

    pcall(vim.api.nvim_buf_set_name, buf, name)

    -- set_name leaves the old name behind as an empty buffer, as :file does
    local stale = vim.fn.bufnr("^" .. vim.fn.escape(old, "\\/.*$^~[]") .. "$")

    if stale > 0 and stale ~= buf and not vim.api.nvim_buf_is_loaded(stale) then
        pcall(vim.api.nvim_buf_delete, stale, { force = true })
    end
end

-- the title is set after the shell starts and changes with each command
vim.api.nvim_create_autocmd({ "TermOpen", "TermRequest", "TermLeave", "BufEnter", "BufLeave" }, {
    callback = function(args)
        vim.defer_fn(function()
            name_terminal(args.buf)
        end, 100)
    end,
})
