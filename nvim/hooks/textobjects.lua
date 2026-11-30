-- lua_add {{{
-- select
local select_maps = {
    ["@function.outer"] = "am",
    ["@function.inner"] = "im",
    ["@class.outer"] = "ac",
    ["@class.inner"] = "ic",
}
for group, key in pairs(select_maps) do
    vim.keymap.set({ "x", "o" }, key, function()
        require("nvim-treesitter-textobjects.select").select_textobject(group)
    end, { desc = "select " .. group })
end

vim.keymap.set("n", "<Leader>on", function()
    require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
end, { desc = "swap with next parameter" })
vim.keymap.set("n", "<Leader>op", function()
    require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
end, { desc = "swap with previous parameter" })

local move_maps = {
    ["@function.outer"] = { next_start = "]m", next_end = "]M", prev_start = "[m", prev_end = "[M" },
    ["@class.outer"] = { next_start = "]]", next_end = "][", prev_start = "[[", prev_end = "[]" },
}
for group, maps in pairs(move_maps) do
    vim.keymap.set({ "n", "x", "o" }, maps.next_start, function()
        require("nvim-treesitter-textobjects.move").goto_next_start(group)
    end, { desc = "goto next " .. group .. " start" })
    vim.keymap.set({ "n", "x", "o" }, maps.next_end, function()
        require("nvim-treesitter-textobjects.move").goto_next_end(group)
    end, { desc = "goto next " .. group .. " end" })
    vim.keymap.set({ "n", "x", "o" }, maps.prev_start, function()
        require("nvim-treesitter-textobjects.move").goto_previous_start(group)
    end, { desc = "goto previous " .. group .. " start" })
    vim.keymap.set({ "n", "x", "o" }, maps.prev_end, function()
        require("nvim-treesitter-textobjects.move").goto_previous_end(group)
    end, { desc = "goto previous " .. group .. " end" })
end

-- }}}

-- lua_source {{{
require("nvim-treesitter-textobjects").setup({})
-- }}}
