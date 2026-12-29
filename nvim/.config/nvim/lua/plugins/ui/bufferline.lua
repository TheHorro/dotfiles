return {
	"akinsho/bufferline.nvim",
	event = "VeryLazy",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	version = "*",
	config = function()
		-- Keep quickfix buffers out of the buffer list
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "qf",
			callback = function()
				vim.opt_local.buflisted = false
				vim.opt_local.bufhidden = "wipe"
			end,
		})

		require("bufferline").setup({
			options = {
				mode = "buffers",
				always_show_bufferline = false, -- hidden while only one buffer is open
				numbers = "none",
				separator_style = "thin",
				close_command = function(bufnr)
					Snacks.bufdelete(bufnr)
				end,
				right_mouse_command = function(bufnr)
					Snacks.bufdelete(bufnr)
				end,
				indicator = { style = "icon", icon = "▎" },
				modified_icon = "●",
				close_icon = "",
				left_trunc_marker = " ",
				right_trunc_marker = " ",
				max_name_length = 30,
				max_prefix_length = 15,
				tab_size = 21,
				diagnostics = "nvim_lsp",
				diagnostics_update_in_insert = false,
				show_buffer_icons = true,
				show_buffer_close_icons = true,
				show_close_icon = false,
				show_tab_indicators = true,
				sort_by = function(a, b)
					return vim.fn.getftime(a.path) > vim.fn.getftime(b.path)
				end,
				hover = { enabled = true, delay = 200, reveal = { "close" } },
			},
		})
	end,
}
