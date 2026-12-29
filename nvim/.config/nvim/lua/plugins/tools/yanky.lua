return {
  "gbprod/yanky.nvim",

  config = function()
    local yanky_ok, yanky = pcall(require, "yanky")
    if not yanky_ok then
      vim.notify("Failed to load yanky.nvim. Functionality will be limited.", vim.log.levels.WARN)
      return
    end
    vim.keymap.set("n", "p", "<Plug>(YankyPutAfter)")
    vim.keymap.set("n", "P", "<Plug>(YankyPutBefore)")
    vim.keymap.set("n", "<c-n>", "<Plug>(YankyCycleForward)")
    vim.keymap.set("n", "<c-p>", "<Plug>(YankyCycleBackward)")

    yanky.setup({
      -- Configure ring history
      ring = {
        -- History settings with performance optimizations
        history_length = 30, -- oldest entries are dropped automatically
        storage = "memory",                                -- Use memory for faster access

        -- Sync with system clipboard
        sync_with_numbered_registers = true,

        -- Cancel yank if cursor position changed during operation
        cancel_event = "update",

        -- Clean unused entries periodically to reduce memory usage
        ignore_registers = { "_" }, -- Ignore the black hole register
      },

      -- Picker setup (used by Snacks.picker.yanky)
      picker = {
        select = {
          action = function(entry)
            require("yanky.picker").actions.put("p", false)(entry)
          end,
        },
      },

      -- System clipboard integration
      system_clipboard = {
        sync_with_ring = true,
      },

      -- Highlighting settings - reduced duration for better performance
      highlight = {
        on_put = true,
        on_yank = true,
        timer = 100, -- Reduced from 150ms for better performance
      },

      -- Preserve cursor position on put
      preserve_cursor_position = {
        enabled = true,
      },

      -- Clean up duplicates in the yank history to save memory
      deduplicate = true,
    })

    -- Optimize treesitter integration - only use when treesitter is already loaded
    if package.loaded["nvim-treesitter"] then
      vim.g.yanky_use_treesitter = true
    end
  end,
}
