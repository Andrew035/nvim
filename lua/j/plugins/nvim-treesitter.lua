return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main", -- Pulling the new rewrite
	lazy = false,
	config = function()
		-- 1. The setup module name changed
		require("nvim-treesitter").setup({})

		-- 2. 'ensure_installed' is gone. You must use the install API directly:
		local parsers = {
			"c",
			"cpp",
			"lua",
			"vim",
			"vimdoc",
			"rust",
			"go",
			"javascript",
			"typescript",
			"tsx",
			"html",
			"sql",
			"css",
			"python",
			"asm",
			"markdown",
			"java",
		}
		require("nvim-treesitter").install(parsers)

		-- 3. Highlighting and Indents are no longer handled by the plugin.
		-- You must tell Neovim to turn them on natively whenever a file opens:
		vim.api.nvim_create_autocmd("FileType", {
			callback = function()
				-- Safely start native Neovim treesitter highlighting
				pcall(vim.treesitter.start)

				-- Enable native treesitter indentation
				vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}
