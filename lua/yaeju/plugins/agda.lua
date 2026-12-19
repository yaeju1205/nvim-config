-- writing agda without agda-mode: a \name typed before a space, or on leaving insert, turns into its
-- symbol, as in emacs (\to → \== ≡), and treesitter colours it
vim.filetype.add({
    extension = { agda = "agda" },
    pattern = { [".*%.lagda%.md"] = "agda" },
})

-- the names agda-mode uses, for the symbols a proof needs most
local symbols = {
    ["to"] = "→", ["r"] = "→", ["l"] = "←", ["lr"] = "↔",
    ["all"] = "∀", ["forall"] = "∀", ["ex"] = "∃",
    ["=="] = "≡", ["ne"] = "≢", ["<="] = "≤", [">="] = "≥",
    ["bN"] = "ℕ", ["bZ"] = "ℤ", ["bB"] = "𝔹",
    ["::"] = "∷", ["o"] = "∘", ["x"] = "×", ["u"] = "⊎",
    ["[["] = "⟦", ["]]"] = "⟧", ["<"] = "⟨", [">"] = "⟩",
    ["Gl"] = "λ", ["lambda"] = "λ", ["GS"] = "Σ", ["GP"] = "Π",
    ["and"] = "∧", ["or"] = "∨", ["neg"] = "¬",
    ["bot"] = "⊥", ["top"] = "⊤", ["in"] = "∈", ["sub"] = "⊆",
    ["qed"] = "∎", ["ell"] = "ℓ",
    ["_0"] = "₀", ["_1"] = "₁", ["_2"] = "₂", ["_3"] = "₃", ["_n"] = "ₙ",
    ["^1"] = "¹", ["^2"] = "²",
}

-- the \name just before the cursor, if it is one of the symbols
local function expand(past)
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))

    -- after leaving insert the cursor sits on the last letter, not past it
    col = col + (past or 0)
    local before = vim.api.nvim_get_current_line():sub(1, col)
    local name = before:match("\\(%S+)$")

    if name and symbols[name] then
        vim.api.nvim_buf_set_text(0, row - 1, col - #name - 1, row - 1, col, { symbols[name] })
    end
end

vim.api.nvim_create_autocmd("FileType", {
    pattern = "agda",
    callback = function(args)
        pcall(vim.treesitter.start, args.buf, "agda")

        -- a space ends the name; the text can't change while a key is being typed, so
        -- space is a map that turns the name, then types itself
        vim.keymap.set("i", "<Space>", function()
            expand()
            vim.api.nvim_feedkeys(" ", "ni", false)
        end, { buffer = args.buf })

        vim.api.nvim_create_autocmd("InsertLeave", {
            buffer = args.buf,
            callback = function()
                expand(1)
            end,
        })
    end,
})
