-----------------------------------------------------------
-- Diagnostic and LSP Integration Utilities
--
-- This module provides functions for working with diagnostics:
-- - Viewing and navigating errors (show_all_errors, jump_to_error)
--
-- The utilities enhance the built-in LSP diagnostic capabilities
-- with more user-friendly interfaces and additional functionality.
-----------------------------------------------------------

local M = {}
local notify = require("util.notifications")

-- Function to show all linter errors in a floating window
function M.show_all_errors()
	local diagnostics = vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })

	if #diagnostics == 0 then
		notify.editor("No linter errors found", notify.categories.STATUS)
		return
	end

	-- Format diagnostics
	local formatted = {}
	for _, diag in ipairs(diagnostics) do
		local line = diag.lnum + 1
		local col = diag.col + 1
		local msg = diag.message
		local source = diag.source or "unknown"
		table.insert(formatted, string.format("%d:%d - [%s] %s", line, col, source, msg))
	end

	-- Create buffer and window
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, formatted)

	-- Get window dimensions
	local max_width = 0
	for _, line in ipairs(formatted) do
		max_width = math.max(max_width, #line)
	end

	local width = math.min(max_width + 2, 80)
	local height = math.min(#formatted, 10)

	-- Configure window
	local opts = {
		relative = "editor",
		width = width,
		height = height,
		row = (vim.o.lines - height) / 2,
		col = (vim.o.columns - width) / 2,
		style = "minimal",
		border = "rounded",
		title = " Linter Errors ",
		title_pos = "center",
	}

	local win = vim.api.nvim_open_win(buf, true, opts)

	-- Set window options
	vim.api.nvim_set_option_value("winblend", 0, { win = win })
	vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

	-- Add syntax highlighting
	vim.api.nvim_set_option_value("filetype", "diagnostics", { buf = buf })
	vim.api.nvim_buf_set_extmark(buf, vim.api.nvim_create_namespace(""), 0, 0, { end_col = -1, hl_group = "ErrorMsg" })

	-- Set buffer keymaps
	vim.api.nvim_buf_set_keymap(buf, "n", "q", ":q<CR>", { noremap = true, silent = true })
	vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":q<CR>", { noremap = true, silent = true })
	vim.api.nvim_buf_set_keymap(
		buf,
		"n",
		"<CR>",
		[[<cmd>lua require('util.diagnostics').jump_to_error()<CR>]],
		{ noremap = true, silent = true }
	)
	vim.api.nvim_buf_set_keymap(buf, "n", "j", "j", { noremap = true, silent = true })
	vim.api.nvim_buf_set_keymap(buf, "n", "k", "k", { noremap = true, silent = true })
end

-- Function to jump to error location from the floating window
function M.jump_to_error()
	local line = vim.api.nvim_get_current_line()
	local line_num = tonumber(line:match("(%d+):"))
	if line_num then
		vim.cmd("q") -- Close the floating window
		local col = tonumber(line:match("%d+:(%d+)")) or 0
		vim.api.nvim_win_set_cursor(0, { line_num, col - 1 }) -- Move to line
		vim.cmd("normal! zz") -- Center the view
		vim.diagnostic.open_float() -- Show the diagnostic at current position
	end
end

return M
