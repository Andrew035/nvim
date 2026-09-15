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
			"luadoc",
			"vim",
			"vimdoc",
			"query",
			"rust",
			"go",
			"java",
			"python",
			"javascript",
			"typescript",
			"tsx",
			"jsdoc",
			"html",
			"css",
			"json",
			"jsonc",
			"yaml",
			"toml",
			"sql",
			"asm",
			"bash",
			"regex",
			"diff",
			"markdown",
			"markdown_inline",
			"gitcommit",
		}
		-- require("nvim-treesitter").install(parsers)
		local installed = require("nvim-treesitter.config").get_installed("parsers")
		local missing = vim.tbl_filter(function(p)
			return not vim.tbl_contains(installed, p)
		end, parsers)
		if #missing > 0 then
			require("nvim-treesitter").install(missing)
		end

		-- 3. Highlighting and Indents are no longer handled by the plugin.
		-- You must tell Neovim to turn them on natively whenever a file opens:
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev)
				local lang = vim.treesitter.language.get_lang(ev.match)
				if not lang then
					return
				end
				-- no parser -> leave the ftplugin's indent alone
				if not vim.treesitter.get_parser(ev.buf, lang, { error = false }) then
					return
				end
				-- skip treesitter entirely on huge files
				local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(ev.buf))
				if ok and stats and stats.size > 1024 * 1024 then
					return
				end
				vim.treesitter.start(ev.buf, lang)
				vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}
