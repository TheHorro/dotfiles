return {
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    lazy = true,
    event = "InsertEnter",
    dependencies = {
      {
        "rafamadriz/friendly-snippets",
        config = function() end, -- Empty config to prevent auto-loading
      },
    },
    build = "make install_jsregexp",
    config = function()
      -- Initialize LuaSnip with minimal configuration
      local ls = require("luasnip")
      ls.setup({
        history = true,
        region_check_events = "CursorMoved,CursorMovedI",
        delete_check_events = "TextChanged,TextChangedI",
        update_events = "TextChanged,TextChangedI",
        enable_autosnippets = true,
        -- Store visual selection for use in snippets
        store_selection_keys = "<Tab>",
        -- Exit snippet on unmatched events
        ext_opts = {
          [require("luasnip.util.types").choiceNode] = {
            active = {
              virt_text = {{"●", "DiagnosticWarn"}},
            },
          },
        },
      })

      

      require("luasnip.loaders.from_lua").lazy_load({ paths = { vim.fn.stdpath("config") .. "/luasnippets" } })

      -- Let blink.cmp handle Tab navigation primarily
      -- Only set up select mode mapping for when snippet placeholders are selected
      vim.keymap.set("s", "<Tab>", function()
        if ls.jumpable(1) then
          ls.jump(1)
        else
          -- Feed Tab key to let it behave normally
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Tab>", true, false, true), "n", false)
        end
      end, { silent = true })
      
      vim.keymap.set("s", "<S-Tab>", function()
        if ls.jumpable(-1) then
          ls.jump(-1)
        else
          -- Feed S-Tab key to let it behave normally
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<S-Tab>", true, false, true), "n", false)
        end
      end, { silent = true })

      -- Clear snippet jump points when leaving insert mode
      vim.api.nvim_create_autocmd("InsertLeave", {
        callback = function()
          if ls.session.current_nodes[vim.api.nvim_get_current_buf()] 
            and not ls.session.jump_active then
            ls.unlink_current()
          end
        end,
      })
      
      -- Debug command to check snippet state
      vim.api.nvim_create_user_command("LuaSnipInfo", function()
        local info = {
          in_snippet = ls.in_snippet(),
          jumpable_forward = ls.jumpable(1),
          jumpable_backward = ls.jumpable(-1),
          active_node = ls.session.current_nodes[vim.api.nvim_get_current_buf()] and "yes" or "no",
          mode = vim.fn.mode()
        }
        print(vim.inspect(info))
      end, {})
    end
  },
  {
    "iurimateus/luasnip-latex-snippets.nvim",
    -- Load only for tex files to keep startup fast
    ft = "tex",
    dependencies = { "L3MON4D3/LuaSnip", "lervag/vimtex" },
    config = function()
      require('luasnip-latex-snippets').setup({
        use_treesitter = false, -- use vimtex to detect math zones
        allow_on_markdown = true, -- If you want LaTeX snippets in .md files too
      })
    end,
  },
}
