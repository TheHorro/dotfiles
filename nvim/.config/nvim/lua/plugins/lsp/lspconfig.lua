return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },

	config = function()
		vim.diagnostic.config({
			virtual_text = false,
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = "",
					[vim.diagnostic.severity.WARN] = "",
					[vim.diagnostic.severity.INFO] = "󰠠",
					[vim.diagnostic.severity.HINT] = "",
				},
			},
			underline = true,
			update_in_insert = false,
			severity_sort = true,
		})

		local capabilities = vim.lsp.protocol.make_client_capabilities()
		local ok, blink = pcall(require, "blink.cmp")
		if ok then
			capabilities = blink.get_lsp_capabilities(capabilities)
		end

		local function root_with_lang(bufnr, on_dir)
			bufnr = bufnr or vim.api.nvim_get_current_buf()
			local root = vim.fs.root(bufnr, { ".git", ".ltex", "main.tex" })
				or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
			if root then
				local f = io.open(root .. "/.ltex-lang", "r")
				if f then
					vim.b[bufnr].ltex_language = vim.trim(f:read("l") or "")
					f:close()
				end
			end
			on_dir(root)
		end

		---------------------------------------------------------------------------
		-- specific Server configs
		---------------------------------------------------------------------------
		-- lua_ls
		-- installs by AUR: `yay -S lua-language-server` as Mason has version issues of libs bc of Arch
		vim.lsp.config(
			"lua_ls",
			vim.tbl_deep_extend("force", {
				cmd = { "lua-language-server" },
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						diagnostics = {
							globals = { "vim" },
						},
						workspace = {
							checkThirdParty = false,
							library = {
								vim.fn.expand("$VIMRUNTIME/lua"),
								vim.fn.stdpath("config") .. "/lua",
							},
						},
					},
				},
			}, {
				capabilities = capabilities,
			})
		)

		-- texlab
		vim.lsp.config("texlab", {
			cmd = { "texlab" },
			capabilities = capabilities,
			settings = {
				texlab = {
					build = { onSave = false }, -- vimtex compiles continuously
					chktex = { onEdit = false, onOpenAndSave = false },
					diagnostics = {
						ignoredPatterns = { "Unused label" },
					},
					diagnosticsDelay = 300,
				},
			},
		})

		-- LTeX
		vim.lsp.config("ltex_plus", {
			cmd = { "ltex-ls-plus" },
			filetypes = { "bib", "gitcommit", "org", "plaintex", "rst", "rnoweb", "tex", "pandoc", "quarto", "rmd" },
			-- root_dir = vim.fs.root(0, { ".git", ".ltex", "main.tex" }),
			root_dir = root_with_lang,
			capabilities = capabilities,
			settings = {
				ltex = {
					language = "de-DE",
					enabled = { "latex", "tex", "bib" },
				},
			},
			on_attach = function(client, bufnr)
				local lang = vim.b[bufnr].ltex_language
				if lang and lang ~= "" then
					client.config.settings.ltex.language = lang
				end
				local ltex_extra = require("ltex_extra")
				if not vim.g.ltex_extra_initialized then
					vim.g.ltex_extra_initialized = true
					local langs = { client.config.settings.ltex.language }
					for _, l in ipairs({ "de-DE", "en-GB" }) do
						if not vim.tbl_contains(langs, l) then
							table.insert(langs, l)
						end
					end
					ltex_extra.setup({
						load_langs = langs,
						path = (client.config.root_dir or vim.fn.getcwd()) .. "/.ltex",
					})
				end
				-- setup() only reads the .ltex files when it sees the client attach. Here the
				-- client is already attached, so read them explicitly (also after :lsp restart).
				ltex_extra.reload()
			end,
		})

		vim.lsp.config("pyright", {
			cmd = { "pyright-langserver", "--stdio" },
			capabilities = capabilities,
			settings = {
				python = {
					-- Conda ml-Umgebung fix eingetragen
					analysis = {
						autoSearchPaths = true,
						useLibraryCodeForTypes = true,
						typeCheckingMode = "basic",
					},
				},
			},
		})

		-- ruff (Linter + Formatter, ersetzt flake8/black/isort)
		-- installieren via: yay -S python-ruff (oder: pip install ruff in ml-env)
		vim.lsp.config("ruff", {
			cmd = { "ruff", "server" },
			on_attach = function(client, bufnr)
				-- Ruff übernimmt Formatting, Pyright nur Type-Checking
				-- Hover-Infos kommen von Pyright, nicht Ruff
				client.server_capabilities.hoverProvider = false
			end,
			capabilities = capabilities,
			init_options = {
				settings = {
					lineLength = 100,
					lint = {
						select = { "E", "F", "I", "UP" }, -- pycodestyle, pyflakes, isort, pyupgrade
					},
				},
			},
		})

		vim.lsp.config("clangd", {
			cmd = { "clangd" },
			filetypes = { "c", "cpp" },
			root_markers = {
				".clangd",
				".clang-tidy",
				".clang-format",
				"compile_commands.json",
				"compile_flags.txt",
				".git",
			},
			capabilities = capabilities,
		})

		vim.lsp.config("cssls", {
			capabilities = capabilities,
			settings = {
				css = {
					validate = true,
					lint = {
						unknownAtRules = "ignore", -- silences @define-color errors
					},
					customData = {
						vim.fn.expand(os.getenv("HOME") .. "/.config/nvim/custom-data/css.json"),
					},
				},
			},
		})

		vim.lsp.config("qmlls", {
			cmd = { "/usr/lib/qt6/bin/qmlls", "-E" },
			root_markers = { ".qmlls.ini", "shell.qml", ".git" },
			handlers = {
				["textDocument/publishDiagnostics"] = function(err, result, ctx)
					if result and result.diagnostics then
						result.diagnostics = vim.tbl_filter(function(d)
							return not (d.message:match("import") and d.message:match("qs%."))
						end, result.diagnostics)
					end
					vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
				end,
			},
		})

		vim.lsp.enable({ "lua_ls", "pyright", "ruff", "texlab", "ltex_plus", "clangd", "cssls", "qmlls" })

		vim.api.nvim_create_autocmd({ "LspAttach" }, {
			callback = function(args)
				local client = vim.lsp.get_client_by_id(args.data.client_id)
				if not client then
					return
				end

				if client.name == "stylua" then
					client:stop()
				end
			end,
		})
	end,
}
