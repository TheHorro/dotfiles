-- plugins/venv.lua
return {
	"linux-cultist/venv-selector.nvim",
	dependencies = {
		"neovim/nvim-lspconfig",
		"folke/snacks.nvim",
	},
	config = function()
		require("venv-selector").setup({
			settings = {
				options = {
					picker = "snacks",
				},
				search = {
					-- Pfad zu deinen Mamba-Umgebungen anpassen:
					anaconda_envs = {
						command = "fd bin/python$ ~/miniforge3/envs --full-path --color never -E /proc",
					},
					anaconda_base = {
						command = "fd /python$ ~/miniforge3/bin --full-path --color never -E /proc",
					},
				},
			},
		})
	end,
	keys = {
		{ "<leader>vs", "<cmd>VenvSelect<cr>", desc = "Python Env wählen" },
	},
}
