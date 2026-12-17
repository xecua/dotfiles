return {
    root_dir = function(bufnr, on_dir)
        if vim.fs.basename(vim.api.nvim_buf_get_name(bufnr)):match("^claude%-prompt%-.+%.md$") then
            return
        end
        on_dir(vim.fs.root(bufnr, { ".git" }))
    end,
}
