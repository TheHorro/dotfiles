return {
	{
		"mason-org/mason.nvim",
		-- Load at startup so Mason's bin dir is on PATH before the first LSP server starts
		lazy = false,
		dependencies = {},
		config = function()
			-- Minimal setup for initial loading
			require("mason").setup({
				ui = {
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})
		end,
	},
	{
		"mason-org/mason-lspconfig.nvim",
		event = "VeryLazy", -- Load after startup is complete
		dependencies = { "mason.nvim" },
		config = function()
			require("mason-lspconfig").setup({
				-- Only list essential servers to install via mason
				ensure_installed = {
					"pyright",
				},
				-- Servers are enabled manually in lspconfig.lua
				automatic_enable = false,
			})
		end,
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		event = "VeryLazy",
		dependencies = { "mason.nvim" },
		config = function()
			require("mason-tool-installer").setup({
				ensure_installed = {
					-- "stylua",  -- lua formatter (using system version instead)
					"clangd",
				},
				-- Install tools when needed, not at startup
				auto_update = false,
				run_on_start = false,
			})
		end,
	},
}
