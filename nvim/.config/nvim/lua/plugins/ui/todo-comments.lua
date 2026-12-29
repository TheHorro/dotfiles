-----------------------------------------------------------
-- Todo Comments Plugin
--
-- This module configures todo-comments.nvim for enhanced TODO highlighting
-- and navigation. It provides:
-- - Syntax highlighting for TODO, HACK, NOTE, FIX, WARNING etc.
-- - Snacks picker for searching TODOs
-- - Keymappings for navigating between TODOs
-- - Custom colors for different comment types
--
-- The plugin uses treesitter for accurate comment detection across
-- many languages and formats.
-----------------------------------------------------------

return {
  'folke/todo-comments.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
  },
  event = { 'BufReadPost', 'BufNewFile' },
  cmd = { 'TodoQuickFix', 'TodoLocList', 'TodoTrouble' },
  keys = {
    { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo comment" },
    { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous todo comment" },
  },
  config = function()
    require('todo-comments').setup({
      signs = true,      -- Show icons in the signs column
      sign_priority = 8, -- Sign priority
      -- Keywords recognized as todo comments with stylized icons
			keywords = {
				FIX = {
					icon = " ", -- icon used for the sign, and in search results
					color = "error", -- can be a hex color, or a named color (see below)
					alt = { "FIXME", "BUG", "FIXIT", "ISSUE" }, -- a set of other keywords that all map to this FIX keywords
					-- signs = false, -- configure signs for some keywords individually
				},
				TODO = { icon = " ", color = "info" },
				HACK = { icon = " ", color = "warning", alt = { "DON SKIP" } },
				WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
				PERF = { icon = " ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
				NOTE = { icon = " ", color = "hint", alt = { "INFO", "READ", "COLORS" } },
				TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
			},
      -- Highlight groups (colors)
      colors = {
        error = { "DiagnosticError", "ErrorMsg", "#DC2626" },
        warning = { "DiagnosticWarning", "WarningMsg", "#FBBF24" },
        info = { "DiagnosticInfo", "#2563EB" },
        hint = { "DiagnosticHint", "#10B981" },
        default = { "Identifier", "#7C3AED" },
        test = { "Identifier", "#FF00FF" },
      },

      -- Merge keywords from LSP diagnostics sources
      merge_keywords = true,

      -- Highlighting of the line containing the todo comment
      highlight = {
        multiline = true,         -- Enable multine todo comments
        multiline_pattern = "^.", -- Start the pattern for the multiline match
        multiline_context = 10,   -- Extra lines that will be re-evaluated

        -- Pattern to match within the comment
        pattern = [[.*<(KEYWORDS)\s*:]], -- []:

        -- Boolean or virtual text provider to use
        comments_only = true, -- Only apply to comments
      },

      -- Use built-in search
      search = {
        command = "rg",
        args = {
          "--color=never",
          "--no-heading",
          "--with-filename",
          "--line-number",
          "--column",
        },
        -- Regex that will be used to match keywords.
        pattern = [[\b(KEYWORDS):]], -- ripgrep regex
      },
    })

    -- Add which-key mappings using modern API
    local has_which_key, which_key = pcall(require, "which-key")
    if has_which_key then
      which_key.add({
        -- Add to FIND group (ft = find todos)
        { "<leader>ft", function() Snacks.picker.todo_comments() end, desc = "todos", icon = "󰄬" },

        -- NOTE: TODO group is now under <leader>t (was <leader>T) to avoid conflict with TEMPLATES
        -- The actual TODO mappings are defined in which-key.lua
      })
    end
  end,
}
