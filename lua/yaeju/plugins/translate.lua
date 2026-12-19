vim.plugin.namespace("yaeju-translate", function()
    vim.plugin.install("acidsugarx/babel.nvim")(function()
        local babel = require("babel")

        babel.setup({
            target = "ko",
            float = {
                border = vim.g.border_style,
            },
            -- babel always maps these two, so point them at unreachable keys
            keymaps = {
                translate = "<Plug>(babel-translate)",
                translate_word = "<Plug>(babel-translate-word)",
                lang = false,
                swap = false,
                history = false,
                provider = false,
            },
        })

        local function rename(suffix, callback, opts)
            pcall(vim.api.nvim_del_user_command, "Babel" .. suffix)
            vim.api.nvim_create_user_command("Translate" .. suffix, callback, opts or {})
        end

        rename("", function(opts)
            if opts.args ~= "" then
                babel.translate(opts.args)
            elseif opts.range > 0 then
                babel.translate_range(opts.line1, opts.line2)
            else
                babel.translate_selection()
            end
        end, { nargs = "?", range = true, desc = "Translate text" })

        rename("Word", function() babel.translate_word() end)
        rename("Repeat", function() babel.repeat_last_translation() end)
        rename("Lang", function() babel.select_languages() end)
        rename("Swap", function() babel.swap_languages() end)
        rename("History", function() babel.show_history() end)
        rename("HistoryClear", function() babel.clear_history() end)
        rename("Settings", function() babel.select_provider() end)
    end)
end)
