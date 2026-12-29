-- Helper function for global keymap definitions with descriptions
local function map(mode, key, cmd, options, description)
	local opts = vim.tbl_deep_extend("force", { noremap = true, silent = true, desc = description }, options or {})
	vim.keymap.set(mode, key, cmd, opts)
end

-- Helper function for buffer-local keymap definitions
local function buf_map(bufnr, mode, key, cmd, description)
	vim.api.nvim_buf_set_keymap(bufnr or 0, mode, key, cmd, { noremap = true, silent = true, desc = description })
end

----------------------------------------
-- BUFFER-SPECIFIC KEYMAP FUNCTIONS  --
----------------------------------------

-- Terminal-specific keybindings (called by terminal filetype autocmd)
function _G.set_terminal_keymaps()
	-- Lock terminal window to prevent buffer switching
	vim.wo.winfixbuf = true

	-- Terminal navigation
	-- Skip escape mapping for Claude Code to allow its internal normal mode
	buf_map(0, "t", "<esc>", "<C-\\><C-n>", "Exit terminal mode")
	buf_map(0, "t", "<C-h>", "<Cmd>wincmd h<CR>", "Navigate left")
	buf_map(0, "t", "<C-j>", "<Cmd>wincmd j<CR>", "Navigate down")
	buf_map(0, "t", "<C-k>", "<Cmd>wincmd k<CR>", "Navigate up")
	buf_map(0, "t", "<C-l>", "<Cmd>wincmd l<CR>", "Navigate right")

	-- Terminal resizing
	buf_map(0, "t", "<M-Right>", "<Cmd>vertical resize -2<CR>", "Resize right")
	buf_map(0, "t", "<M-Left>", "<Cmd>vertical resize +2<CR>", "Resize left")
	buf_map(0, "t", "<M-l>", "<Cmd>vertical resize -2<CR>", "Resize right")
	buf_map(0, "t", "<M-h>", "<Cmd>vertical resize +2<CR>", "Resize left")

	-- Note: AI keybindings (C-c for Claude Code, C-g for Avante) are defined globally in this file
end

-- Markdown-specific keybindings (called by markdown filetype autocmd)
function _G.set_markdown_keymaps()
	-- Attempt to load autolist module for intelligent list management
	local ok, autolist = pcall(require, "plugins.tools.autolist.util")

	-- Configure markdown-appropriate tab settings
	vim.opt_local.tabstop = 2
	vim.opt_local.shiftwidth = 2
	vim.opt_local.softtabstop = 2

	-- Configure keybindings with autolist integration if available
	if ok and autolist and autolist.operations then
		-- Smart list management through autolist handlers

		-- Intelligent Enter key handling for list continuation
		vim.keymap.set(
			"i",
			"<CR>",
			autolist.operations.enter_handler,
			{ expr = true, buffer = true, desc = "Smart list handling for Enter" }
		)

		-- Smart tab handling for list indentation
		vim.keymap.set(
			"i",
			"<Tab>",
			autolist.operations.tab_handler,
			{ expr = true, buffer = true, desc = "Smart list indent" }
		)

		vim.keymap.set(
			"i",
			"<S-Tab>",
			autolist.operations.shift_tab_handler,
			{ expr = true, buffer = true, desc = "Smart list unindent" }
		)

		vim.keymap.set(
			"i",
			"<C-D>",
			autolist.operations.shift_tab_handler,
			{ expr = true, buffer = true, desc = "Smart list unindent (C-D)" }
		)

		-- Normal mode list operations
		vim.keymap.set(
			"n",
			"<C-n>",
			"<cmd>AutolistIncrementCheckbox<CR>",
			{ buffer = true, desc = "Increment checkbox" }
		)

		vim.keymap.set(
			"n",
			"<A-n>",
			"<cmd>AutolistDecrementCheckbox<CR>",
			{ buffer = true, desc = "Decrement checkbox" }
		)

		vim.keymap.set("n", "o", "o<cmd>AutolistNewBullet<cr>", { buffer = true, desc = "New bullet below" })
		vim.keymap.set("n", "O", "O<cmd>AutolistNewBulletBefore<cr>", { buffer = true, desc = "New bullet above" })
		vim.keymap.set("n", ">", ">><cmd>AutolistRecalculate<cr>", { buffer = true, desc = "Indent bullet" })
		vim.keymap.set("n", "<", "<<<cmd>AutolistRecalculate<cr>", { buffer = true, desc = "Unindent bullet" })

		-- List recalculation is handled by <leader>rr in which-key

		-- Smart deletion that maintains list consistency
		vim.keymap.set("n", "dd", "dd<cmd>AutolistRecalculate<cr>", { buffer = true, desc = "Delete and recalculate" })
		vim.keymap.set("v", "d", "d<cmd>AutolistRecalculate<cr>", { buffer = true, desc = "Delete and recalculate" })
	else
		-- Fallback keybindings when autolist module is unavailable
		buf_map(0, "i", "<CR>", "<CR><cmd>AutolistNewBullet<cr>", "New bullet point")
		buf_map(0, "n", "o", "o<cmd>AutolistNewBullet<cr>", "New bullet below")
		buf_map(0, "n", "O", "O<cmd>AutolistNewBulletBefore<cr>", "New bullet above")
		buf_map(0, "n", "<C-n>", "<cmd>lua IncrementCheckbox()<CR>", "Increment checkbox")
		buf_map(0, "n", "<A-n>", "<cmd>lua DecrementCheckbox()<CR>", "Decrement checkbox")
	end
end

---------------------------------
-- GLOBAL KEYBOARD MAPPINGS   --
---------------------------------
-- Disable potentially problematic default mappings
map("n", "<C-z>", "<nop>", {}, "Disable suspend")

-- Terminal window management
map({ "n", "t" }, "<C-t>", function()
	Snacks.terminal()
end, {}, "Toggle terminal")

------------------------
-- TEXT EDITING KEYS --
------------------------

-- Improved default text manipulation behaviors
map("n", "E", "ge", {}, "Go to end of previous word")
map("v", "Y", "y$", {}, "Yank to end of line")

-- Screen positioning and cursor centering
map("n", "m", "zt", {}, "Center cursor at top")
map("v", "m", "zt", {}, "Center cursor at top")

-- Window navigation using Ctrl+hjkl
map("n", "<C-h>", "<C-w>h", {}, "Navigate left")
map("n", "<C-j>", "<C-w>j", {}, "Navigate down")
map("n", "<C-k>", "<C-w>k", {}, "Navigate up")
map("n", "<C-l>", "<C-w>l", {}, "Navigate right")

-- Window resizing with Alt+arrows and Alt+hl
map("n", "<A-Left>", ":vertical resize -2<CR>", {}, "Decrease width")
map("n", "<A-Right>", ":vertical resize +2<CR>", {}, "Increase width")
map("n", "<A-h>", ":vertical resize -2<CR>", {}, "Decrease width")
map("n", "<A-l>", ":vertical resize +2<CR>", {}, "Increase width")

-- Buffer navigation (sorted by modification time)
local buffer_utils = require("util.buffer")
map("n", "<TAB>", function()
	buffer_utils.goto_buffer(1, 1)
end, {}, "Next buffer")
map("n", "<S-TAB>", function()
	buffer_utils.goto_buffer(1, -1)
end, {}, "Previous buffer")

-- <C-i> and <Tab> send the same key in most terminals. With the Kitty keyboard
-- protocol they differ, so keep <C-i> as jump-forward there.
map("n", "<C-i>", "<C-i>", {}, "Jump forward in jump list")

-- Line and selection movement with Alt+jk
map("n", "<A-j>", "<Esc>:m .+1<CR>==", {}, "Move line down")
map("n", "<A-k>", "<Esc>:m .-2<CR>==", {}, "Move line up")
map("x", "<A-j>", ":move '>+1<CR>gv-gv", {}, "Move selection down")
map("x", "<A-k>", ":move '<-2<CR>gv-gv", {}, "Move selection up")

-- Enhanced scrolling that keeps cursor centered
map("n", "<c-u>", "<c-u>zz", {}, "Scroll up with centering")
map("n", "<c-d>", "<c-d>zz", {}, "Scroll down with centering")

-- Quickfix list navigation (centered cursor for visibility)
map("n", "]q", "<cmd>cnext<cr>zz", {}, "Next quickfix item")
map("n", "[q", "<cmd>cprev<cr>zz", {}, "Previous quickfix item")
map("n", "]Q", "<cmd>clast<cr>zz", {}, "Last quickfix item")
map("n", "[Q", "<cmd>cfirst<cr>zz", {}, "First quickfix item")

-- Location list navigation (buffer-local quickfix)
map("n", "]l", "<cmd>lnext<cr>zz", {}, "Next location list item")
map("n", "[l", "<cmd>lprev<cr>zz", {}, "Previous location list item")
map("n", "]L", "<cmd>llast<cr>zz", {}, "Last location list item")
map("n", "[L", "<cmd>lfirst<cr>zz", {}, "First location list item")

-- Display line navigation (respects word wrapping)
map("v", "<S-h>", "g^", {}, "Go to start of display line")
map("v", "<S-l>", "g$", {}, "Go to end of display line")
map("n", "<S-h>", "g^", {}, "Go to start of display line")
map("n", "<S-l>", "g$", {}, "Go to end of display line")

-- Smart indentation that preserves selection
map("v", "<", "<gv", {}, "Decrease indent and reselect")
map("v", ">", ">gv", {}, "Increase indent and reselect")
map("n", "<", "<S-v><<esc>", {}, "Decrease indent for line")
map("n", ">", "<S-v>><esc>", {}, "Increase indent for line")

-- Visual line navigation (J/K for wrapped lines)
map("n", "J", "gj", {}, "Move down display line")
map("n", "K", "gk", {}, "Move up display line")
map("v", "J", "gj", {}, "Move down display line")
map("v", "K", "gk", {}, "Move up display line")

-- Disable F1 Help
map("n", "<F1>", "<NOP>")
map("v", "<F1>", "<NOP>")
map("i", "<F1>", "<NOP>")
