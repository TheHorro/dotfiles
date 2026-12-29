return {
  "dense-analysis/ale",
  event = "BufReadPre",
  config = function()
    vim.g.ale_linters_explicit = 1
    vim.g.ale_fix_on_save = 0
    vim.g.ale_fixers = {
      ['*'] = {'remove_trailing_lines', 'trim_whitespace'}
    }

    vim.g.ale_linters = {
      markdown = {'vale'},
      text = {'vale'},
      rst = {'vale'},
      tex = {'vale'}
    }

    vim.keymap.set('n', '[e', '<Plug>(ale_previous_wrap)')
    vim.keymap.set('n', ']e', '<Plug>(ale_next_wrap)')


    -- Per-buffer spell language: German first if the first line looks German
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "markdown", "text", "rst", "tex" },
      callback = function()
        local first_line = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] or ""
        vim.opt_local.spelllang = first_line:match("[ßüöä]") and "de,en_us" or "en_us,de"
      end,
    })
  end
}
