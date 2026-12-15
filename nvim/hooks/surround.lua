-- lua_add {{{
vim.g["operator#surround#blocks"] = {
    ["-"] = {
        -- なんか知らんが効かん
        { block = { "（", "）" }, motionwise = { "char", "line", "block" }, keys = { "fP" } },
        { block = { "「", "」" }, motionwise = { "char", "line", "block" }, keys = { "fB" } },
        { block = { "『", "』" }, motionwise = { "char", "line", "block" }, keys = { "fD" } },
    },
    javascript = {
        { block = { "/", "/" }, motionwise = { "char", "line", "block" }, keys = { "/" } },
    },
    typescript = {
        { block = { "/", "/" }, motionwise = { "char", "line", "block" }, keys = { "/" } },
    },
    javascriptreact = {
        { block = { "/", "/" }, motionwise = { "char", "line", "block" }, keys = { "/" } },
    },
    typescriptreact = {
        { block = { "/", "/" }, motionwise = { "char", "line", "block" }, keys = { "/" } },
    },
    astro = {
        { block = { "/", "/" }, motionwise = { "char", "line", "block" }, keys = { "/" } },
    },
    vue = {
        { block = { "/", "/" }, motionwise = { "char", "line", "block" }, keys = { "/" } },
    },
}

local function is_operator_surround_disabled_buffer()
    local filetype = vim.opt_local.ft:get()
    return vim.tbl_contains({
        "goda-fi-ff",
        "goda-fi-filer",
        "qf",
        "fugitive",
        "gitsigns-blame",
        "gitsigns-diff",
    }, filetype)
end

local augroup = vim.api.nvim_create_augroup("OperatorSurround", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = "*",
    callback = function()
        if not is_operator_surround_disabled_buffer() then
            vim.keymap.set("n", "sa", "<Plug>(operator-surround-append)", { buffer = true })
            vim.keymap.set("n", "sd", "<Plug>(operator-surround-delete)", { buffer = true })
            vim.keymap.set("n", "sr", "<Plug>(operator-surround-replace)", { buffer = true })
        end
    end,
})
-- }}}
