return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		-- Visual Styles & UI
		styles = {
			blame_lines = {
				width = 0.6,
				height = 0.6,
				border = "rounded",
				title = " Git Blame ",
				title_pos = "center",
				ft = "git",
			},
		},
		---@class snacks.indent.Config
		indent = {
			enabled = true,
			indent = {
				priority = 1,
				char = "│",
				only_scope = false,
				only_current = false,
				-- Rainbow guides, colors are set in config() below
				hl = {
					"SnacksIndent1",
					"SnacksIndent2",
					"SnacksIndent3",
					"SnacksIndent4",
					"SnacksIndent5",
					"SnacksIndent6",
					"SnacksIndent7",
					"SnacksIndent8",
				},
			},
			animate = { enabled = false },
			scope = {
				enabled = true,
				priority = 200,
				underline = false,
				hl = "SnacksIndentScope",
			},
			chunk = {
				-- set to true to draw scopes as ┌─ └─ chunks instead of a line
				enabled = true,
				-- only show chunk scopes in the current window
				only_current = false,
				priority = 200,
				hl = "SnacksIndentChunk", ---@type string|string[] hl group for chunk scopes
				char = {
					corner_top = "┌",
					corner_bottom = "└",
					-- corner_top = "╭",
					-- corner_bottom = "╰",
					horizontal = "─",
					vertical = "│",
					arrow = ">",
				},
			},
			-- No guides in these filetypes or in special buffers
			filter = function(buf)
				local excluded = { "help", "dashboard", "Trouble", "lazy", "mason", "notify", "tex", "markdown" }
				return vim.g.snacks_indent ~= false
					and vim.b[buf].snacks_indent ~= false
					and vim.bo[buf].buftype == ""
					and not vim.tbl_contains(excluded, vim.bo[buf].filetype)
			end,
		},
		---@class snacks.input.Config
		input = {
			enabled = true,
			backdrop = true,
			position = "float",
			border = "rounded",
			title_pos = "center",
			expand = true,
		},
		notifier = {
			enabled = true,
			timeout = 4000,
			level = vim.log.levels.TRACE,
			style = "compact",
			top_down = true,
		},

		-- Picker & Explorer
		picker = require("plugins.tools.snacks.picker").picker,

		-- Essential Modules
		explorer = { enabled = true, replace_netrw = true },
		bigfile = { enabled = true, size = 100 * 1024 },
		dashboard = {
			enabled = true,
			preset = require("plugins.tools.snacks.dashboard").preset,
			sections = require("plugins.tools.snacks.dashboard").sections,
		},
		git = { enabled = true },
		gitbrowse = { enabled = true },
		lazygit = { enabled = true },
		-- notify = { enabled = true },
		quickfile = { enabled = true },
		rename = { enabled = true },
		scope = { enabled = true },

		statuscolumn = { enabled = false },
		terminal = { enabled = true },
		words = { enabled = true },
		bufdelete = { enabled = true },

		image = require("plugins.tools.snacks.image").image,
	},
	config = function(_, opts)
		local indent_colors = {
			"#E06C75",
			"#E5E07B",
			"#61AFEF",
			"#D19A66",
			"#98C379",
			"#C678DD",
			"#56B6C2",
			"#ABB2BF",
		}

		local function set_indent_hl()
			for i, color in ipairs(indent_colors) do
				vim.api.nvim_set_hl(0, "SnacksIndent" .. i, { fg = color, nocombine = true })
			end
			vim.api.nvim_set_hl(0, "SnacksIndentScope", { fg = "#C678DD", bold = true, nocombine = true })
		end
		set_indent_hl()
		-- Colorschemes clear highlights, so set them again after every switch
		vim.api.nvim_create_autocmd("ColorScheme", { callback = set_indent_hl })

		local snacks = require("snacks")
		snacks.setup(opts)

		local original_select = vim.ui.select
		vim.ui.select = function(items, select_opts, on_choice)
			select_opts = select_opts or {}

			-- If it's a confirmation/deletion, use the tiny "cursor" layout
			if select_opts.kind == "confirmation" or select_opts.kind == "file_deletion" then
				return snacks.picker.select(items, select_opts, function(item)
					on_choice(item)
				end, {
					layout = {
						preset = "cursor",
						width = 0.2,
						height = 0.15,
					},
					main = { border = "rounded" },
					preview = false,
				})
			end

			-- Default: use the standard Snacks ui_select (dropdown style)
			return original_select(items, select_opts, on_choice)
		end
	end,
}
