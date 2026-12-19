vim.plugin.namespace("yaeju-github", function()
    vim.plugin.install("pwntester/octo.nvim", {
        requires = {
            { origin = "nvim-lua/plenary.nvim" },
            { origin = "ibhagwan/fzf-lua" },
        },
    })(function()
        require("octo").setup({
            picker = "fzf-lua",
            enable_builtin = true,
        })

        vim.keymap.set("n", "<leader>gp", "<cmd>Octo pr list<CR>", { desc = "Octo: PR 목록" })
        vim.keymap.set("n", "<leader>gi", "<cmd>Octo issue list<CR>", { desc = "Octo: 이슈 목록" })
        vim.keymap.set("n", "<leader>gs", "<cmd>Octo search<CR>", { desc = "Octo: 검색" })
    end)

    local cache_root = vim.fn.stdpath("cache") .. "/gh-repos"

    local function parse(input)
        local s = vim.trim(input)
            :gsub("^https?://", "")
            :gsub("^github%.com/", "")
            :gsub("%.git$", "")
        local owner, repo, rest = s:match("^([^/]+)/([^/#?]+)/?(.*)$")
        if not owner then
            return nil
        end
        local ref, file
        local kind, after = rest:match("^(%a+)/(.+)$")
        if kind == "blob" or kind == "tree" then
            ref, file = after:match("^([^/]+)/?([^#?]*)")
        end
        if file == "" then
            file = nil
        end
        return owner .. "/" .. repo, ref, file
    end

    local function open(dir, file)
        vim.cmd.tabnew()
        vim.cmd.tcd(vim.fn.fnameescape(dir))
        if file then
            vim.cmd.edit(vim.fn.fnameescape(dir .. "/" .. file))
        else
            require("oil").open(dir)
        end
    end

    local function browse(input, refresh)
        local repo, ref, file = parse(input)
        if not repo then
            vim.notify("Gh: owner/repo 또는 GitHub URL 이 필요해", vim.log.levels.ERROR)
            return
        end
        local dir = cache_root .. "/" .. repo .. (ref and ("@" .. ref) or "")
        local exists = vim.fn.isdirectory(dir) == 1

        if exists and not refresh then
            open(dir, file)
            return
        end

        local cmd
        if exists then
            cmd = { "sh", "-c", "git fetch --depth 1 origin HEAD && git reset --hard FETCH_HEAD" }
        else
            vim.fn.mkdir(vim.fs.dirname(dir), "p")
            cmd = { "gh", "repo", "clone", repo, dir, "--", "--depth", "1" }
            if ref then
                vim.list_extend(cmd, { "--branch", ref })
            end
        end

        vim.notify("Gh: " .. repo .. (exists and " 갱신 중..." or " 받는 중..."))
        vim.system(cmd, { text = true, cwd = exists and dir or nil }, vim.schedule_wrap(function(res)
            if res.code ~= 0 then
                vim.notify("Gh: 실패\n" .. (res.stderr or ""), vim.log.levels.ERROR)
                return
            end
            open(dir, file)
        end))
    end

    local function pick(refresh)
        require("fzf-lua").fzf_exec(
            "gh repo list --limit 1000 --json nameWithOwner --jq '.[].nameWithOwner'",
            {
                prompt = "GitHub> ",
                actions = {
                    ["default"] = function(selected)
                        if selected[1] then
                            browse(selected[1], refresh)
                        end
                    end,
                },
            }
        )
    end

    vim.api.nvim_create_user_command("Gh", function(opts)
        if opts.args == "" then
            pick(opts.bang)
        else
            browse(opts.args, opts.bang)
        end
    end, { nargs = "?", bang = true, desc = "GitHub 저장소 코드 열기" })

    vim.keymap.set("n", "<leader>gr", "<cmd>Gh<CR>", { desc = "GitHub: 내 저장소 코드 열기" })
end)
