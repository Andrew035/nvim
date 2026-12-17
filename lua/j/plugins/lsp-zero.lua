return {
	{
		"VonHeikemen/lsp-zero.nvim",
		branch = "v3.x",
		lazy = true,
		config = false,
		init = function()
			-- Disable automatic setup, we are doing it manually
			vim.g.lsp_zero_extend_cmp = 0
			vim.g.lsp_zero_extend_lspconfig = 0
		end,
	},
	{
		"williamboman/mason.nvim",
		event = "VeryLazy",
		init = function()
			-- mason only puts its bin/ on PATH once it loads, which is after the
			-- first buffer is read; nvim-lint runs on BufReadPost and would
			-- otherwise find no sqlfluff when nvim is opened on a file.
			vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH
		end,
		config = function()
			require("mason").setup({ PATH = "skip" })

			-- Formatters/linters that mason-lspconfig doesn't know about.
			local tools = { "pgformatter", "sqlfluff" }
			local registry = require("mason-registry")
			registry.refresh(function()
				for _, name in ipairs(tools) do
					local ok, pkg = pcall(registry.get_package, name)
					if ok and not pkg:is_installed() then
						pkg:install()
					end
				end
			end)
		end,
	},

	{
		"windwp/nvim-ts-autotag",
		ft = {
			"javascript",
			"javascriptreact",
			"typescript",
			"typescriptreact",
			"html",
			"astro",
		},
		config = function()
			require("nvim-ts-autotag").setup()
		end,
	},
	{ "mfussenegger/nvim-jdtls", ft = "java", dependencies = { "mfussenegger/nvim-dap" } },

	-- Autocompletion
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			{ "hrsh7th/cmp-buffer" },
			{ "hrsh7th/cmp-path" },
			{
				"L3MON4D3/LuaSnip",
				dependencies = {
					"saadparwaiz1/cmp_luasnip",
					"rafamadriz/friendly-snippets",
				},
			},
		},
		config = function()
			-- Here is where you configure the autocompletion settings.
			local lsp_zero = require("lsp-zero")
			lsp_zero.extend_cmp()

			-- And you can configure cmp even more, if you want to.
			local cmp = require("cmp")
			local cmp_action = lsp_zero.cmp_action()

			require("luasnip.loaders.from_vscode").lazy_load()

			require("luasnip").setup({
				history = false,
				region_check_events = { "InsertEnter", "CursorHold" },
				delete_check_events = { "TextChanged", "InsertLeave" },
			})

			cmp.setup({
				experimental = {
					ghost_text = false,
				},
				formatting = lsp_zero.cmp_format({ details = true }),

				preselect = cmp.PreselectMode.None,
				completion = {
					completeopt = "menu,menuone,noinsert,noselect",
				},

				sources = {
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "path" },
					{ name = "buffer", keyword_length = 3 },
				},

				mapping = cmp.mapping.preset.insert({
					["<CR>"] = cmp.mapping(function(fallback)
						if cmp.visible() and cmp.get_active_entry() then
							cmp.confirm({ select = false })
						else
							fallback()
						end
					end, { "i", "s" }),
					["<C-n>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_next_item()
						else
							fallback()
						end
					end, { "i", "s" }),
					["<C-p>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item()
						else
							fallback()
						end
					end, { "i", "s" }),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-u>"] = cmp.mapping.scroll_docs(-4),
					["<C-d>"] = cmp.mapping.scroll_docs(4),
					["<C-f>"] = cmp_action.luasnip_jump_forward(),
					["<C-b>"] = cmp_action.luasnip_jump_backward(),
				}),

				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},
			})

			local cmp_autopairs = require("nvim-autopairs.completion.cmp")
			cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
		end,
	},

	-- LSP
	{
		"neovim/nvim-lspconfig",
		cmd = { "LspInfo", "LspInstall", "LspStart" },
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			{ "hrsh7th/cmp-nvim-lsp" },
			{ "williamboman/mason-lspconfig.nvim" },
		},
		config = function()
			-- This is where all the LSP shenanigans will live
			local lsp_zero = require("lsp-zero")

			-- mason-lspconfig v2 removed the `handlers` option. Every server
			-- installed through Mason is now started with vim.lsp.enable(), so
			-- shared defaults and per-server settings go through vim.lsp.config().
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				desc = "LSP keymaps",
				callback = function(event)
					-- see :help lsp-zero-keybindings
					-- to learn the available actions
					lsp_zero.default_keymaps({ buffer = event.buf })
				end,
			})

			-- Severity icons live in the virtual text rather than the sign
			-- column: gitsigns owns the one gutter cell we reserve (see
			-- gitsigns.lua), so diagnostics render entirely at end-of-line.
			local diagnostic_icons = {
				[vim.diagnostic.severity.ERROR] = "●",
				[vim.diagnostic.severity.WARN] = "▲",
				[vim.diagnostic.severity.INFO] = "■",
				[vim.diagnostic.severity.HINT] = "◆",
			}

			vim.diagnostic.config({
				signs = false,
				severity_sort = true,
				underline = true,
				-- The one real perf lever on this table. False means the stream of
				-- diagnostics a server emits while you type never forces a redraw
				-- mid-keystroke; they settle once you leave insert mode.
				update_in_insert = false,
				virtual_text = {
					spacing = 2,
					-- Name the server only when several are attached and disagree;
					-- otherwise "(lua_ls)" on every line is pure noise.
					source = "if_many",
					prefix = function(diagnostic)
						return diagnostic_icons[diagnostic.severity] or "●"
					end,
				},
				float = {
					border = "rounded",
					source = "if_many",
					header = "",
					prefix = "",
				},
				-- ]d, [d and <C-w>d are neovim 0.11+ defaults; this only makes the
				-- jumps open the float, so long messages are readable in full.
				-- on_jump, not the older `jump.float = true`: that spelling is
				-- deprecated as of 0.12 and goes away in 0.14.
				jump = {
					on_jump = function(_, bufnr)
						vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
					end,
				},
			})

			-- (Optional) Configure lua language server for neovim
			vim.lsp.config("lua_ls", lsp_zero.nvim_lua_ls())

			vim.lsp.config("pyright", {
				settings = {
					pyright = {
						disableOrganizeImports = true,
					},
					python = {
						analysis = {
							diagnosticSeverityOverrides = {
								reportUnusedImport = "none",
								reportUnusedVariable = "none",
							},
						},
					},
				},
			})

			vim.lsp.config("tailwindcss", {
				filetypes = {
					"html",
					"css",
					"scss",
					"javascript",
					"javascriptreact",
					"typescript",
					"typescriptreact",
					"svelte",
					"astro",
				},
				settings = {
					tailwindCSS = {
						experimental = {
							classRegex = {
								{ "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
								{ "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
								{ "clsx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
							},
						},
					},
				},
			})

			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
					"--function-arg-placeholders",
					"--offset-encoding=utf-16",
				},
			})

			-- Upstream sets workspace_required, so the server never attaches
			-- unless a postgres-language-server.jsonc exists. Without that file
			-- it still gives syntax errors and keyword completion; add one (with
			-- a db connection) to a project for schema-aware completion and
			-- type checking. Formatting is left to pg_format via conform.
			vim.lsp.config("postgres_lsp", {
				root_markers = { "postgres-language-server.jsonc", ".git" },
				workspace_required = false,
				on_attach = function(client)
					client.server_capabilities.documentFormattingProvider = false
					client.server_capabilities.documentRangeFormattingProvider = false
				end,
			})

			vim.lsp.config("ruff", {
				on_attach = function(client)
					client.server_capabilities.hoverProvider = false
				end,
			})

			require("mason-lspconfig").setup({
				-- servers listed here are installed on demand and, because
				-- automatic_enable defaults to true, enabled with the config above
				ensure_installed = {
					"lua_ls",
					"vtsls",
					"eslint",
					"html",
					"cssls",
					"jsonls",
					"emmet_language_server",
					"astro",
					"tailwindcss",
					"pyright",
					"ruff",
					"clangd",
					"postgres_lsp",
				},
				-- jdtls must NOT be auto-started;
				automatic_enable = { exclude = { "jdtls" } },
			})
		end,
	},
}
