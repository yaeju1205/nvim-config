vim.plugin.namespace("yaeju-statusline", function()
    vim.plugin.install("nvim-mini/mini.icons")(function()
        local function highlight_string(hl, str)
            return "%#" .. hl .. "#" .. str .. "%*"
        end

        local file_type_map = {
            ["typescriptreact"] = "tsx",
            ["javascriptreact"] = "jsx",
            ["typescript"] = "ts",
            ["javascript"] = "js",
        }

        vim.statusline = {}
        vim.statusline.render = function()
            local file_name = vim.fn.expand("%:t")
            local file_icon, file_icon_hl = vim.icons.get("file", file_name)
            if not file_icon then
                file_icon, file_icon_hl = vim.icons.get("default", "file")
            end

            local file_type = vim.bo.filetype
            if file_type == "" then
                file_type = "text"
            else
                file_type = file_type_map[file_type] or file_type
            end

            local file_icon_text = highlight_string(file_icon_hl, file_icon)
            local file_path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:.")

            -- a terminal shows the title its program sets, like fish's folder or the command
            -- running, not term://~//12345:/usr/bin/fish; % would be read as a statusline item
            if vim.bo.buftype == "terminal" then
                local term_icon, term_icon_hl = vim.icons.get("filetype", "terminal")

                file_icon_text = highlight_string(term_icon_hl, term_icon)
                file_path = (vim.b.term_title or "terminal"):gsub("%%", "%%%%")
                file_type = "term"
            end

            local branch = vim.b.gitsigns_status_dict
            local branch_text = ""
            if branch and branch.head and branch.head ~= "" then
                local branch_icon, branch_icon_hl = vim.icons.get("directory", ".git")

                branch_text = highlight_string(branch_icon_hl, branch_icon) .. " " .. branch.head
            end

            local diag_count = vim.diagnostic.count()
            local error_count, warn_count = diag_count[1], diag_count[2]
            error_count, warn_count = error_count or 0, warn_count or 0

            local error_icon = vim.g.icons_style == "ascii" and "E" or " "
            local warn_icon = vim.g.icons_style == "ascii" and "W" or " "

            local tabs = vim.fn.tabpagenr("$")
            local tab_text = tabs > 1 and (vim.fn.tabpagenr() .. "/" .. tabs .. "  ") or ""

            return table.concat({
                "  ",
                tab_text,
                branch_text,
                "  ",
                file_icon_text .. " " .. file_path,
                "%m%r",
                "%=",
                highlight_string("DiagnosticError", error_icon .. " " .. error_count),
                "  ",
                highlight_string("DiagnosticWarn", warn_icon .. " " .. warn_count),
                " ",
                " " .. file_icon_text .. " " .. file_type .. " ",
                " %p%% ",
                " %l:%c",
                "  ",
            })
        end

        vim.opt.statusline = "%!v:lua.vim.statusline.render()"
    end)
end)
