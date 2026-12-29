return {
	"windwp/nvim-autopairs",
	event = "InsertEnter",
	config = function()
		local autopairs = require("nvim-autopairs")
		local Rule = require("nvim-autopairs.rule")
		local cond = require("nvim-autopairs.conds")

		autopairs.setup({
			check_ts = true,
			ts_config = {
				lua = { "string" },
				javascript = { "template_string" },
				java = false,
				lean = false,
			},
			disable_filetype = { "snacks_picker_input", "spectre_panel" },
			disable_in_macro = true,
			disable_in_replace_mode = true,
			enable_moveright = true,
			ignored_next_char = "",
			enable_check_bracket_line = true,
			map_cr = false,
		})

		local lean_rules = {
			Rule("⟨", "⟩", "lean"),
			Rule("(", ")", "lean"),
			Rule("[", "]", "lean"),
			Rule("{", "}", "lean"),
			Rule("`", "`", "lean"),
			Rule("'", "'", "lean"),
			Rule("«", "»", "lean"),
			Rule("⟪", "⟫", "lean"),
			Rule("⦃", "⦄", "lean"),
		}

		autopairs.add_rules(lean_rules)

		autopairs.add_rules({
			Rule("`", "'", "tex"),
			Rule("$", "$", "tex"),
			Rule(" ", " ")
				:with_pair(function(opts)
					local pair = opts.line:sub(opts.col, opts.col + 1)
					return vim.tbl_contains({ "$$", "()", "{}", "[]", "<>" }, pair)
				end)
				:with_move(cond.none())
				:with_cr(cond.none())
				:with_del(function(opts)
					local col = vim.api.nvim_win_get_cursor(0)[2]
					local context = opts.line:sub(col - 1, col + 2)
					return vim.tbl_contains({ "$  $", "(  )", "{  }", "[  ]", "<  >" }, context)
				end),
			Rule("$ ", " ", "tex"):with_pair(cond.not_after_regex(" ")):with_del(cond.none()),
			Rule("[ ", " ", "tex"):with_pair(cond.not_after_regex(" ")):with_del(cond.none()),
			Rule("{ ", " ", "tex"):with_pair(cond.not_after_regex(" ")):with_del(cond.none()),
			Rule("( ", " ", "tex"):with_pair(cond.not_after_regex(" ")):with_del(cond.none()),
			Rule("< ", " ", "tex"):with_pair(cond.not_after_regex(" ")):with_del(cond.none()),
		})

		autopairs.get_rule("$"):with_move(function(opts)
			return opts.char == opts.next_char:sub(1, 1)
		end)

	end,
}

