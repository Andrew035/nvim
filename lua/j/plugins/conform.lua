return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	opts = {
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
			javascript = { "prettierd", "prettier", stop_after_first = true },
			javascriptreact = { "prettierd", "prettier", stop_after_first = true },
			typescript = { "prettierd", "prettier", stop_after_first = true },
			typescriptreact = { "prettierd", "prettier", stop_after_first = true },
			html = { "prettierd", "prettier", stop_after_first = true },
			-- prettier only knows the .astro parser via prettier-plugin-astro, so
			-- the project needs that devDependency; without it prettierd errors
			-- out rather than handing the buffer to astro-ls.
			astro = { "prettierd", "prettier", stop_after_first = true },
			css = { "prettierd", "prettier", stop_after_first = true },
			scss = { "prettierd", "prettier", stop_after_first = true },
			json = { "prettierd", "prettier", stop_after_first = true },
			jsonc = { "prettierd", "prettier", stop_after_first = true },
			yaml = { "prettierd", "prettier", stop_after_first = true },
			markdown = { "prettierd", "prettier", stop_after_first = true },
			java = { "google-java-format" },
			c = { "clang-format" },
			cpp = { "clang-format" },
			-- conform's name for it; "pgformatter" is only the mason package name
			sql = { "pg_format" },
			asm = { "asmfmt" },
		},
		format_on_save = {
			timeout_ms = 1000, -- Ruff is so fast it won't need this, but good to have
			lsp_format = "fallback",
		},
	},
}
