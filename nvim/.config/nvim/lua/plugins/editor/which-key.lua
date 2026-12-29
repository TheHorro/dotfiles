local notify = require("util.notifications")

return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	dependencies = {
		-- 'echasnovski/mini.nvim',
	},
	opts = {
		preset = "classic",
		delay = function(ctx)
			return ctx.plugin and 0 or 200
		end,
		show_help = false, -- Remove bottom help/status bar
		show_keys = false, -- Remove key hints
		win = {
			border = "rounded",
			padding = { 1, 2 },
			title = false,
			title_pos = "center",
			zindex = 1000,
			wo = {
				winblend = 10,
			},
			bo = {
				filetype = "which_key",
				buftype = "nofile",
			},
		},
		icons = {
			breadcrumb = "»",
			separator = "➜",
			group = "+",
		},
		layout = {
			width = { min = 20, max = 50 },
			height = { min = 4, max = 25 },
			spacing = 3,
			align = "left",
		},
		keys = {
			scroll_down = "<c-d>",
			scroll_up = "<c-u>",
		},
		sort = { "local", "order", "group", "alphanum", "mod" },
		disable = {
			bt = { "help", "quickfix", "terminal", "prompt" },
		},
		triggers = {
			{ "<leader>", mode = { "n", "v" } },
		},
	},
	config = function(_, opts)
		local wk = require("which-key")
		wk.setup(opts)

		-- ============================================================================
		-- HELPER FUNCTIONS FOR FILETYPE DETECTION
		-- ============================================================================

		local function is_latex()
			return vim.tbl_contains({ "tex", "latex", "bib", "cls", "sty" }, vim.bo.filetype)
		end

		local function is_markdown()
			return vim.tbl_contains({ "markdown", "md" }, vim.bo.filetype)
		end

		-- ============================================================================
		-- TOP-LEVEL SINGLE KEY MAPPINGS
		-- ============================================================================

		wk.add({
			{
				"<leader>?",
				function()
					wk.show({ keys = "", mode = "n" })
				end,
				desc = "all keymaps",
				icon = "󰌌",
			},
			{ "<leader>c", "<cmd>vert sb<CR>", desc = "create split", icon = "󰯌" },
			{ "<leader>d", "<cmd>update! | lua Snacks.bufdelete()<CR>", desc = "delete buffer", icon = "󰩺" },
			{
				"<leader>e",
				function()
					Snacks.explorer()
				end,
				desc = "explorer",
				icon = "󰙅",
			},
			{ "<leader>k", "<cmd>close<CR>", desc = "kill split", icon = "󰆴" },
			{ "<leader>q", "<cmd>wa! | qa!<CR>", desc = "write quit", icon = "󰗼" },
			{
				"<leader>u",
				function()
					Snacks.picker.undo()
				end,
				desc = "undo",
				icon = "󰕌",
			},
			{ "<leader>w", "<cmd>wa!<CR>", desc = "write", icon = "󰆓" },
		})

		-- ============================================================================
		-- <leader>f - FIND GROUP
		-- ============================================================================
		wk.add({
			{ "<leader>f", group = "find", icon = "󰍉", mode = { "n", "v" } },
			{
				"<leader>fa",
				function()
					Snacks.picker.files({ cwd = "~/", hidden = true, ignored = true })
				end,
				desc = "all files",
				icon = "󰈙",
			},
			{
				"<leader>fb",
				function()
					Snacks.picker.buffers({ layout = "dropdown" })
				end,
				desc = "buffers",
				icon = "󰓩",
			},
			-- Citations (Snacks picker in util/bibtex.lua)
			{
				"<leader>fc",
				function()
					require("util.bibtex").pick()
				end,
				desc = "citations",
				icon = "󰈙",
			},
			{
				"<leader>ff",
				function()
					Snacks.picker.grep({ layout = "ivy" })
				end,
				desc = "project",
				icon = "󰊄",
			},
			{
				"<leader>fl",
				function()
					Snacks.picker.resume()
				end,
				desc = "last search",
				icon = "󰺄",
			},
			-- Helper logic
			-- { "<leader>fp", "<cmd>lua require('util.misc').copy_buffer_path()<CR>", desc = "copy buffer path", icon = "󰆏" },
			{
				"<leader>fq",
				function()
					Snacks.picker.qflist()
				end,
				desc = "quickfix",
				icon = "󰁨",
			},
			{
				"<leader>fg",
				function()
					Snacks.picker.git_log()
				end,
				desc = "git history",
				icon = "󰊢",
			},
			{
				"<leader>fh",
				function()
					Snacks.picker.help()
				end,
				desc = "help",
				icon = "󰞋",
			},
			{
				"<leader>fk",
				function()
					Snacks.picker.keymaps()
				end,
				desc = "keymaps",
				icon = "󰌌",
			},
			{
				"<leader>fr",
				function()
					Snacks.picker.registers()
				end,
				desc = "registers",
				icon = "󰊄",
			},
			{
				"<leader>fs",
				function()
					Snacks.picker.grep_word()
				end,
				desc = "string",
				icon = "󰊄",
				mode = { "n", "v" },
			},
			{
				"<leader>fw",
				function()
					Snacks.picker.grep_word()
				end,
				desc = "word",
				icon = "󰊄",
				mode = { "n", "v" },
			},
		})

		-- ============================================================================
		-- <leader>g - GIT GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>g", group = "git", icon = "󰊢", mode = { "n", "v" } },
			{
				"<leader>gb",
				function()
					Snacks.picker.git_branches({ remote = true })
				end,
				desc = "branches",
				icon = "󰘬",
			},
			{
				"<leader>gc",
				function()
					Snacks.picker.git_log()
				end,
				desc = "commits",
				icon = "󰜘",
			},
			{ "<leader>gd", "<cmd>Gitsigns diffthis HEAD<CR>", desc = "diff HEAD", icon = "󰦓" },
			{
				"<leader>gg",
				function()
					Snacks.lazygit()
				end,
				desc = "lazygit",
				icon = "󰊢",
			},
			{ "<leader>gh", "<cmd>Gitsigns prev_hunk<CR>", desc = "prev hunk", icon = "󰮲" },
			{ "<leader>gj", "<cmd>Gitsigns next_hunk<CR>", desc = "next hunk", icon = "󰮰" },
			{ "<leader>gl", "<cmd>Gitsigns blame_line<CR>", desc = "line blame", icon = "󰊢", mode = { "n", "v" } },
			{ "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", desc = "preview hunk", icon = "󰆈" },
			{
				"<leader>gs",
				function()
					Snacks.picker.git_status()
				end,
				desc = "status",
				icon = "󰊢",
			},
			{ "<leader>gt", "<cmd>Gitsigns toggle_current_line_blame<CR>", desc = "toggle blame", icon = "󰔡" },
		})

		-- ============================================================================
		-- <leader>h - HELP GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>h", group = "help", icon = "󰞋" },
			{
				"<leader>ha",
				function()
					Snacks.picker.autocmds()
				end,
				desc = "autocommands",
				icon = "󰆘",
			},
			{
				"<leader>hc",
				function()
					Snacks.picker.commmands()
				end,
				desc = "commands",
				icon = "󰘳",
			},
			{
				"<leader>hh",
				function()
					Snacks.picker.help()
				end,
				desc = "help tags",
				icon = "󰞋",
			},
			{
				"<leader>hH",
				function()
					Snacks.picker.highlights()
				end,
				desc = "highlights",
				icon = "󰸱",
			},
			{
				"<leader>hk",
				function()
					Snacks.picker.keymaps()
				end,
				desc = "keymaps",
				icon = "󰌌",
			},
			{ "<leader>hL", "<cmd>Lazy<CR>", desc = "lazy plugin manager", icon = "󰒲" },
			{
				"<leader>hm",
				function()
					Snacks.picker.man()
				end,
				desc = "man pages",
				icon = "󰈙",
			},
			{ "<leader>hM", "<cmd>Mason<CR>", desc = "mason lsp installer", icon = "󰏖" },
		})

		-- ============================================================================
		-- <leader>i - LSP & LINT GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>i", group = "lsp", icon = "󰅴", mode = { "n", "v" } },
			{
				"<leader>ib",
				function()
					Snacks.picker.diagnostics({ filter = { bufnr = 0 } })
				end,
				desc = "buffer diagnostics",
				icon = "󰒓",
			},
			-- { "<leader>iB", "<cmd>LintToggle buffer<CR>", desc = "toggle buffer linting", icon = "󰔡" },
			{
				"<leader>ic",
				"<cmd>lua vim.lsp.buf.code_action()<CR>",
				desc = "code action",
				icon = "󰌵",
				mode = { "n", "v" },
			},
			{
				"<leader>id",
				function()
					Snacks.picker.lsp_definitions()
				end,
				desc = "definition",
				icon = "󰳦",
			},
			{ "<leader>iD", "<cmd>lua vim.lsp.buf.declaration()<CR>", desc = "declaration", icon = "󰳦" },
			-- { "<leader>ig", "<cmd>LintToggle<CR>", desc = "toggle global linting", icon = "󰔡" },
			{ "<leader>ih", "<cmd>lua vim.lsp.buf.hover()<CR>", desc = "help", icon = "󰞋" },
			{
				"<leader>ii",
				function()
					Snacks.picker.lsp_implementations()
				end,
				desc = "implementations",
				icon = "󰡱",
			},
			{ "<leader>il", "<cmd>lua vim.diagnostic.open_float()<CR>", desc = "line diagnostics", icon = "󰒓" },
			{
				"<leader>iL",
				function()
					require("lint").try_lint()
				end,
				desc = "lint file",
				icon = "󰁨",
			},
			{ "<leader>in", function()
				vim.diagnostic.jump({ count = 1, float = true })
			end, desc = "next diagnostic", icon = "󰮰" },
			{ "<leader>ip", function()
				vim.diagnostic.jump({ count = -1, float = true })
			end, desc = "previous diagnostic", icon = "󰮲" },
			{
				"<leader>ir",
				function()
					Snacks.picker.lsp_references()
				end,
				desc = "references",
				icon = "󰌹",
			},
			{ "<leader>iR", "<cmd>lua vim.lsp.buf.rename()<CR>", desc = "rename", icon = "󰑕" },
			{ "<leader>is", "<cmd>lsp restart<CR>", desc = "restart lsp", icon = "󰜉" },
			{
				"<leader>it",
				function()
					local clients = vim.lsp.get_clients({ bufnr = 0 })
					if #clients > 0 then
						vim.cmd("LspStop")
						require("util.notifications").lsp(
							"LSP stopped",
							require("util.notifications").categories.USER_ACTION
						)
					else
						vim.cmd("LspStart")
						require("util.notifications").lsp(
							"LSP started",
							require("util.notifications").categories.USER_ACTION
						)
					end
				end,
				desc = "toggle lsp",
				icon = "󰔡",
			},
		})

		-- ============================================================================
		-- <leader>l - LATEX GROUP
		-- ============================================================================

		wk.add({
			-- Group header (static name, conditional visibility)
			{ "<leader>l", group = "latex", icon = "󰙩", cond = is_latex },

			-- LaTeX-specific mappings
			{
				"<leader>lb",
				"<cmd>terminal bibexport -o %:p:r.bib %:p:r.aux<CR>",
				desc = "bib export",
				icon = "󰈝",
				cond = is_latex,
			},
			{ "<leader>lc", "<cmd>VimtexCompile<CR>", desc = "compile", icon = "󰖷", cond = is_latex },
			{ "<leader>le", "<cmd>VimtexErrors<CR>", desc = "errors", icon = "󰅚", cond = is_latex },
			{
				"<leader>lf",
				function()
					require("conform").format({ async = true })
				end,
				desc = "format",
				icon = "󰉣",
				cond = is_latex,
			},
			{ "<leader>li", "<cmd>VimtexTocOpen<CR>", desc = "index", icon = "󰋽", cond = is_latex },
			{ "<leader>lk", "<cmd>VimtexClean<CR>", desc = "kill aux", icon = "󰩺", cond = is_latex },
			{ "<leader>lm", "<plug>(vimtex-context-menu)", desc = "menu", icon = "󰍉", cond = is_latex },
			{ "<leader>lv", "<cmd>VimtexView<CR>", desc = "view", icon = "󰛓", cond = is_latex },
			{ "<leader>lw", "<cmd>VimtexCountWords!<CR>", desc = "word count", icon = "󰆿", cond = is_latex },
			{ "<leader>lx", "<cmd>:VimtexClearCache All<CR>", desc = "clear cache", icon = "󰃢", cond = is_latex },
		})

		-- ============================================================================
		-- <leader>r - RUN GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>r", group = "run", icon = "󰌵" },
			{
				"<leader>rd",
				function()
					notify.toggle_debug_mode()
				end,
				desc = "toggle debug mode",
				icon = "󰃤",
			},
			{
				"<leader>rl",
				"<cmd>lua require('util.diagnostics').show_all_errors()<CR>",
				desc = "show linter errors",
				icon = "󰅚",
			},
			{
				"<leader>rM",
				function()
					Snacks.notifier.show_history()
				end,
				desc = "show messages",
				icon = "󰍡",
			},
			{ "<leader>ro", "za", desc = "toggle fold under cursor", icon = "󰘖" },
			{ "<leader>rr", "<cmd>AutolistRecalculate<CR>", desc = "reorder list", icon = "󰔢", cond = is_markdown },
		})

		-- ============================================================================
		-- <leader>s - SURROUND GROUP
		-- ============================================================================
		--
		-- wk.add({
		--   { "<leader>s", group = "surround", icon = "󰅪", mode = { "n", "v" } },
		--   { "<leader>sc", "<Plug>(nvim-surround-change)", desc = "change", icon = "󰏫" },
		--   { "<leader>sd", "<Plug>(nvim-surround-delete)", desc = "delete", icon = "󰚌" },
		--   { "<leader>ss", "<Plug>(nvim-surround-normal)", desc = "surround", icon = "󰅪", mode = "n" },
		--   { "<leader>ss", "<Plug>(nvim-surround-visual)", desc = "surround selection", icon = "󰅪", mode = "v" },
		-- })
		--
		-- ============================================================================
		-- <leader>S - SESSIONS GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>S", group = "sessions", icon = "󰆔" },
			{ "<leader>Sd", "<cmd>SessionManager delete_session<CR>", desc = "delete", icon = "󰚌" },
			{ "<leader>Sl", "<cmd>SessionManager load_session<CR>", desc = "load", icon = "󰉖" },
			{ "<leader>Ss", "<cmd>SessionManager save_current_session<CR>", desc = "save", icon = "󰆓" },
		})

		-- ============================================================================
		-- <leader>t - TODO GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>t", group = "todo", icon = "󰄬" },
			{ "<leader>tl", "<cmd>TodoLocList<CR>", desc = "todo location list", icon = "󰈙" },
			{
				"<leader>tn",
				function()
					require("todo-comments").jump_next()
				end,
				desc = "next todo",
				icon = "󰮰",
			},
			{
				"<leader>tp",
				function()
					require("todo-comments").jump_prev()
				end,
				desc = "previous todo",
				icon = "󰮲",
			},
			{ "<leader>tq", "<cmd>TodoQuickFix<CR>", desc = "todo quickfix", icon = "󰁨" },
			{
				"<leader>tt",
				function()
					Snacks.picker.todo_comments()
				end,
				desc = "todo picker",
				icon = "󰄬",
			},
		})

		-- ============================================================================
		-- <leader>x - TROUBLE GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>x", group = "trouble", icon = "󰤌", mode = { "n", "v" } },
			{ "<leader>xd", desc = "document diagnostics", icon = "󰦓" },
			{ "<leader>xq", desc = "quickfix list", icon = "", mode = { "n", "v" } },
			{ "<leader>xl", desc = "location list", icon = "", mode = { "n", "v" } },
			{ "<leader>xt", desc = "todos", icon = "", mode = { "n", "v" } },
			{ "<leader>xw", desc = "workspace diagnostics", icon = "󰦓" },
		})
		-- ============================================================================
		-- <leader>y - YANK GROUP
		-- ============================================================================

		wk.add({
			{ "<leader>y", group = "yank", icon = "󰆏", mode = { "n", "v" } },
			{
				"<leader>yc",
				function()
					require("yanky").clear_history()
				end,
				desc = "clear history",
				icon = "󰃢",
			},
			{
				"<leader>yh",
				function()
					Snacks.picker.yanky()
				end,
				desc = "yank history",
				icon = "󰞋",
				mode = { "n", "v" },
			},
		})
	end,
}
