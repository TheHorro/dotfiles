-- Snacks picker for :RemoteStart without arguments (replaces the telescope picker)
local function pick_host()
	local remote_nvim = require("remote-nvim")
	local items = {}

	-- Saved workspaces
	local workspaces = remote_nvim.session_provider:get_config_provider():get_workspace_config()
	for id, ws in pairs(workspaces) do
		items[#items + 1] = {
			text = "workspace " .. id .. " " .. (ws.host or ""),
			label = "workspace",
			name = id,
			workspace = id,
			preview = { text = vim.inspect(ws), ft = "lua" },
		}
	end

	-- Hosts from ssh config files
	local parser = require("remote-nvim.providers.ssh.ssh_config_parser")()
	for _, path in ipairs(remote_nvim.config.ssh_config.ssh_config_file_paths) do
		parser = parser:parse_config_file(path)
	end
	for host, cfg in pairs(parser:get_config()) do
		local lines = { "# Config: " .. cfg.source_file, "" }
		for k, v in vim.spairs(cfg.parsed_config) do
			lines[#lines + 1] = ("  %s %s"):format(k, v)
		end
		items[#items + 1] = {
			text = "ssh " .. host,
			label = "ssh",
			name = host,
			host = host,
			preview = { text = table.concat(lines, "\n"), ft = "sshconfig" },
		}
	end

	items[#items + 1] = { text = "ssh manual input", label = "ssh", name = "Enter host manually…", manual = true }

	local function connect(host)
		remote_nvim.session_provider:get_or_initialize_session({ host = host, provider_type = "ssh" }):launch_neovim()
	end

	Snacks.picker({
		title = "Connect to remote host",
		items = items,
		preview = "preview",
		format = function(item)
			return { { ("%-10s"):format(item.label), "SnacksPickerComment" }, { item.name } }
		end,
		confirm = function(picker, item)
			picker:close()
			if not item then
				return
			end
			vim.schedule(function()
				if item.workspace then
					vim.cmd("RemoteStart " .. item.workspace)
				elseif item.host then
					connect(item.host)
				else
					vim.ui.input({ prompt = "ssh " }, function(input)
						if input and vim.trim(input) ~= "" then
							connect(vim.trim(input))
						end
					end)
				end
			end)
		end,
	})
end

return {
	-- remote-nvim lists telescope in its own lazy spec; the Snacks picker below replaces it
	{ "nvim-telescope/telescope.nvim", enabled = false },
	{
		"amitds1997/remote-nvim.nvim",
		version = "*", -- pin to stable GitHub releases
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
		},
		config = function()
			require("remote-nvim").setup({
				ssh_config_file_paths = { "$HOME/.ssh/config" },
			})

			-- Replace :RemoteStart so the no-argument case uses Snacks instead of Telescope
			local command = require("remote-nvim.command")
			vim.api.nvim_create_user_command("RemoteStart", function(opts)
				if vim.trim(opts.args) == "" then
					pick_host()
				else
					command.RemoteStart(opts)
				end
			end, {
				nargs = "?",
				desc = "Start Neovim on remote machine",
				complete = function()
					return vim.tbl_keys(
						require("remote-nvim").session_provider:get_config_provider():get_workspace_config()
					)
				end,
			})
		end,
	},
}
