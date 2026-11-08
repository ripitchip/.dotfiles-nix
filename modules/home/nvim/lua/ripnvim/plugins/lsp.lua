return {
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"hrsh7th/nvim-cmp",
			"hrsh7th/cmp-nvim-lsp",
			"b0o/schemastore.nvim",
		},
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities(vim.lsp.protocol.make_client_capabilities())
			vim.lsp.config("*", { capabilities = capabilities })

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						workspace = { checkThirdParty = false },
						telemetry = { enable = false },
					},
				},
			})
			vim.lsp.config("rust_analyzer", {
				settings = {
					["rust-analyzer"] = { cargo = { allFeatures = true } },
				},
			})
			vim.lsp.config("ruff", {})
			vim.lsp.config("pyright", {
				filetypes = { "python" },
				settings = {
					python = { analysis = { typeCheckingMode = "off" } },
				},
			})
			vim.lsp.config("nil_ls", {})
			vim.lsp.config("dockerls", {
				settings = {
					docker = { languageserver = { formatter = {} } },
				},
			})
			vim.lsp.config("docker_compose_language_service", {})
			vim.lsp.config("ts_ls", {})
			vim.lsp.config("mdx_analyzer", {})
			vim.lsp.config("marksman", {})
			vim.lsp.config("texlab", {})
			vim.lsp.config("dartls", {})
			vim.lsp.config("ccls", {})
			vim.lsp.config("lemminx", {})
			vim.lsp.config("yamlls", {
				settings = {
					yaml = {
						schemaStore = { enable = false, url = "" },
						schemas = require("schemastore").yaml.schemas(),
					},
				},
			})
			vim.lsp.config("jsonls", {
				settings = {
					json = {
						schemas = require("schemastore").json.schemas(),
						validate = { enable = true },
					},
				},
			})

			vim.lsp.enable({
				"lua_ls",
				"rust_analyzer",
				"ruff",
				"pyright",
				"nil_ls",
				"dockerls",
				"docker_compose_language_service",
				"ts_ls",
				"mdx_analyzer",
				"marksman",
				"texlab",
				"dartls",
				"ccls",
				"lemminx",
				"yamlls",
				"jsonls",
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local bufnr = args.buf
					local bufmap = function(keys, func)
						vim.keymap.set("n", keys, func, { buffer = bufnr })
					end

					bufmap("<leader>r", vim.lsp.buf.rename)
					bufmap("<leader>w", vim.lsp.buf.code_action)

					bufmap("gd", vim.lsp.buf.definition)
					bufmap("gD", vim.lsp.buf.declaration)
					bufmap("gI", vim.lsp.buf.implementation)
					bufmap("<leader>D", vim.lsp.buf.type_definition)

					bufmap("gr", require("telescope.builtin").lsp_references)
					bufmap("<leader>s", require("telescope.builtin").lsp_document_symbols)
					bufmap("<leader>S", require("telescope.builtin").lsp_dynamic_workspace_symbols)

					bufmap("K", vim.lsp.buf.hover)

					vim.api.nvim_buf_create_user_command(bufnr, "Format", function(_)
						vim.lsp.buf.format()
					end, {})
				end,
			})
		end,
	},
}
