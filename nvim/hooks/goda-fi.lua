-- lua_add {{{
local function start(options)
    vim.fn["goda_fi#start"](options)
end

local function start_name(name)
    return function()
        start({ name = name })
    end
end
vim.keymap.set("n", "<Leader>fg", start_name("rg-live"), { desc = "goda-fi: rg (live)" })
vim.keymap.set("n", "<Leader>fd", start_name("fd"), { desc = "goda-fi: fd" })
vim.keymap.set("n", "<Leader>ffd", start_name("fd-all"), { desc = "goda-fi: fd (all)" })
vim.keymap.set("n", "<Leader>fb", start_name("buffer"), { desc = "goda-fi: buffer" })
vim.keymap.set("n", "<Leader>fc", start_name("qflist"), { desc = "goda-fi: quickfix" })
vim.keymap.set("n", "<Leader>fl", start_name("loclist"), { desc = "goda-fi: loclist" })

vim.keymap.set("n", "<Leader>ffg", function()
    -- バッファがあればそのディレクトリ、なければカレントディレクトリを初期値にする
    local default = vim.fs.dirname(vim.api.nvim_buf_get_name(0)) or vim.uv.cwd()
    vim.ui.input({
        prompt = "Base directory: ",
        default = default,
        completion = "dir",
    }, function(input)
        if input == nil then
            return
        end
        start({
            name = "rg-live",
            sourceOptions = { rg = { path = input } },
        })
    end)
end, { desc = "goda-fi: rg (live, rooted)" })
vim.keymap.set("n", "<Leader>fr", function()
    vim.ui.input({ prompt = "Pattern: " }, function(input)
        if input == nil or input == "" then
            return
        end
        start({
            name = "rg",
            sourceParams = { rg = { input = input } },
        })
    end)
end, { desc = "goda-fi: rg (rooted)" })

-- goda-fi/main.go の PatchLocal の名前 (手動で同期する)
local godafi_names = { "rg-live", "rg", "fd", "fd-all", "buffer", "filer", "goda-pm", "qflist", "loclist" }
vim.api.nvim_create_user_command("GodaFi", function(opts)
    start({ name = opts.args })
end, {
    nargs = 1,
    complete = function(arg_lead)
        return vim.tbl_filter(function(name)
            return vim.startswith(name, arg_lead)
        end, godafi_names)
    end,
})

-- filerでpathまでツリーを展開してカーソルを合わせる
local function reveal_in_filer(path, root)
    local dirs = {}
    for dir in vim.fs.parents(path) do
        if dir == root then
            break
        end
        table.insert(dirs, 1, dir)
    end

    -- 子の収集・描画は非同期なので、カーソルが目的の項目に来るまで待つ
    local function wait_cursor_on(p)
        return vim.wait(1000, function()
            local item = vim.fn["goda_fi#ui#get_item"]("filer")
            return type(item.action) == "table" and item.action.path == p
        end, 10)
    end

    for _, dir in ipairs(dirs) do
        start({ name = "filer", resume = true, searchPath = dir })
        if not wait_cursor_on(dir) then
            return
        end
        vim.fn["goda_fi#ui#do_action"]("expandItem", vim.empty_dict(), "filer")
    end
    start({ name = "filer", resume = true, searchPath = path })
end

-- toggleはLua側でやる (uiOptionsのtoggleだとreveal_in_filerのresumeで閉じてしまう)
vim.keymap.set("n", "<C-n>", function()
    if vim.fn["goda_fi#ui#visible"]("filer") == 1 then
        vim.fn["goda_fi#ui#do_action"]("quit", vim.empty_dict(), "filer")
        return
    end

    local buffer_name = vim.api.nvim_buf_get_name(0)
    local cwd = vim.fn.getcwd()
    local stat = vim.uv.fs_stat(buffer_name)

    start({ name = "filer" })
    if stat and stat.type == "file" and vim.startswith(buffer_name, cwd .. "/") then
        reveal_in_filer(buffer_name, cwd)
    end
end)

local augroup = vim.api.nvim_create_augroup("GodaFiConfig", { clear = true })

-- filerからファイルを開く先として、最後にいた通常のウィンドウを覚えておく (`wincmd p` はプラグイン側のwin_gotoidなどで前のウィンドウが変わってしまい当てにならない)
vim.api.nvim_create_autocmd("WinLeave", {
    group = augroup,
    callback = function()
        if
            vim.api.nvim_win_get_config(0).relative == ""
            and vim.bo.buftype == ""
            and not vim.startswith(vim.bo.filetype, "goda-fi-")
        then
            vim.t.goda_fi_filer_target_win = vim.api.nvim_get_current_win()
        end
    end,
})

-- filerが最後のウィンドウになったら閉じる
vim.api.nvim_create_autocmd("WinEnter", {
    group = augroup,
    callback = function()
        if vim.bo.filetype == "goda-fi-filer" and vim.fn.winnr("$") == 1 then
            vim.cmd("quit")
        end
    end,
})

--autocmd.luaにプラグイン依存の設定を書きたくないので。ちょっと面倒だけど
vim.api.nvim_del_autocmd(vim.g.qfopen_autocmd_id)
vim.g.qfopen_autocmd_id = vim.api.nvim_create_autocmd("QuickFixCmdPost", {
    group = augroup,
    pattern = { "grep", "vimgrep", "make" },
    command = "GodaFi qflist",
})
vim.api.nvim_del_autocmd(vim.g.llopen_autocmd_id)
vim.g.llopen_autocmd_id = vim.api.nvim_create_autocmd("QuickFixCmdPost", {
    group = augroup,
    pattern = { "lgrep", "lvimgrep" },
    command = "GodaFi loclist",
})

-- }}}

-- lua_goda-fi-ff {{{
vim.opt_local.cursorline = true
local opts_ff = { buffer = true, silent = true }

local function do_action_ff(action, params)
    return function()
        vim.fn["goda_fi#ui#do_action"](action, params or vim.empty_dict())
    end
end

vim.keymap.set("n", "<CR>", do_action_ff("itemAction"), opts_ff)
vim.keymap.set("n", "a", do_action_ff("chooseAction"), opts_ff)
vim.keymap.set("n", "/", do_action_ff("openFilterWindow"), opts_ff)
vim.keymap.set("n", ",", do_action_ff("toggleSelectItem"), opts_ff)
vim.keymap.set("n", "t", do_action_ff("toggleAllItems"), opts_ff)
vim.keymap.set("n", "f", do_action_ff("itemAction", { name = "quickfix" }), opts_ff)
vim.keymap.set("n", "p", do_action_ff("togglePreview"), opts_ff)
vim.keymap.set("n", "h", do_action_ff("collapseItem"), opts_ff)
vim.keymap.set("n", "l", do_action_ff("expandItem"), opts_ff)
vim.keymap.set("n", "q", do_action_ff("quit"), opts_ff)

-- フィルタの入力中にプレビューが `normal! zz` を実行するとModeChanged c:nが発火し、goda-skkが無効化されてしまう。
-- 入力中だけModeChangedを無視し、閉じるときにgoda-skkのリセットを改めて呼ぶ
local saved_eventignore = nil
vim.api.nvim_create_autocmd("User", {
    pattern = "GodaFi:uiOpenFilterWindow",
    group = augroup,
    callback = function()
        if saved_eventignore == nil then
            saved_eventignore = vim.o.eventignore
            vim.opt.eventignore:append("ModeChanged")
        end
    end,
})
vim.api.nvim_create_autocmd("User", {
    pattern = "GodaFi:uiCloseFilterWindow",
    group = augroup,
    callback = function()
        if saved_eventignore == nil then
            return
        end
        vim.o.eventignore = saved_eventignore
        saved_eventignore = nil
        if vim.fn.exists("#goda_skk_enabled#ModeChanged") == 1 then
            vim.api.nvim_exec_autocmds("ModeChanged", { group = "goda_skk_enabled", pattern = "c:n", modeline = false })
        end
    end,
})
-- }}}

-- lua_goda-fi-filer {{{
vim.opt_local.number = true
vim.opt_local.cursorline = true

local opts_filer = { buffer = true, silent = true }

local function do_action_filer(action, params)
    vim.fn["goda_fi#ui#do_action"](action, params or vim.empty_dict())
end
local function item_action_filer(name, params)
    return function()
        do_action_filer("itemAction", { name = name, params = params })
    end
end
local function get_item_filer()
    return vim.fn["goda_fi#ui#get_item"]()
end

-- 最後にいた通常のウィンドウに移動してからcmdを実行するコマンド文字列
local function open_command(cmd)
    local win = vim.t.goda_fi_filer_target_win
    if win and vim.api.nvim_win_is_valid(win) then
        return string.format("call win_gotoid(%d)|%s", win, cmd)
    end
    return "wincmd p|" .. cmd
end
-- ディレクトリ以外ならcmdで開く
local function open_file(cmd)
    return function()
        if not get_item_filer().isTree then
            do_action_filer("itemAction", { name = "open", params = { command = cmd() } })
        end
    end
end

vim.keymap.set("n", "h", function()
    do_action_filer("collapseItem")
end, opts_filer)
vim.keymap.set("n", "d", item_action_filer("trash"), opts_filer)
-- LSPのdidChangeとかを発動したい
vim.keymap.set("n", "N", item_action_filer("newFile"), opts_filer)
vim.keymap.set("n", "K", item_action_filer("newDirectory"), opts_filer)
vim.keymap.set("n", "R", item_action_filer("rename"), opts_filer)
vim.keymap.set("n", "y", item_action_filer("yank"), opts_filer)
vim.keymap.set("n", "c", item_action_filer("copy"), opts_filer)
vim.keymap.set("n", "m", item_action_filer("move"), opts_filer)
vim.keymap.set("n", "p", item_action_filer("paste"), opts_filer)
vim.keymap.set("n", "u", item_action_filer("undo"), opts_filer)

vim.keymap.set(
    "n",
    "s",
    open_file(function()
        return open_command("wincmd s|drop")
    end),
    opts_filer
)
vim.keymap.set(
    "n",
    "v",
    open_file(function()
        return open_command("wincmd v|drop")
    end),
    opts_filer
)
vim.keymap.set(
    "n",
    "t",
    open_file(function()
        return "tabedit"
    end),
    opts_filer
)
vim.keymap.set(
    "n",
    "e",
    open_file(function()
        local picked_window_id = require("window-picker").pick_window()
        return vim.api.nvim_win_get_number(picked_window_id) .. "wincmd w|drop"
    end),
    opts_filer
)
vim.keymap.set("n", "l", function()
    if get_item_filer().isTree then
        do_action_filer("expandItem", { isInTree = true })
    else
        do_action_filer("itemAction", { name = "open", params = { command = open_command("drop") } })
    end
end, opts_filer)
vim.keymap.set("n", "<LeftRelease>", function()
    local item = get_item_filer()
    if item.isTree and item.__expanded then
        do_action_filer("collapseItem")
    elseif item.isTree then
        do_action_filer("expandItem", { isInTree = true })
    else
        do_action_filer("itemAction", { name = "open", params = { command = open_command("drop") } })
    end
end, opts_filer)

vim.keymap.set("n", "<CR>", function()
    if get_item_filer().isTree then
        do_action_filer("itemAction", { name = "narrow" })
    else
        do_action_filer("itemAction", { name = "open", params = { command = open_command("drop") } })
    end
end, opts_filer)
vim.keymap.set("n", "<BS>", item_action_filer("narrow", { path = ".." }), opts_filer)

-- 隠しファイルの表示切り替え
vim.keymap.set("n", "!", function()
    local current = vim.fn["goda_fi#get_current"]()
    local matchers = vim.deepcopy(((current.sourceOptions or {}).file or {}).matchers or {})
    if vim.list_contains(matchers, "matcherhidden") then
        matchers = vim.tbl_filter(function(matcher)
            return matcher ~= "matcherhidden"
        end, matchers)
    else
        table.insert(matchers, 1, "matcherhidden")
    end

    do_action_filer("updateOptions", { sourceOptions = { file = { matchers = matchers } } })
    do_action_filer("redraw")
end, opts_filer)
-- }}}
