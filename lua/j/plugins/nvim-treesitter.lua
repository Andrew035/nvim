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
			"astro",
			"html",
			"css",
			"json",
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

		-- 3. Highlighting and Indents are no longer handled by the plugin.
		-- You must tell Neovim to turn them on natively whenever a file opens:
		local function start_treesitter(buf, ft)
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			local lang = vim.treesitter.language.get_lang(ft)
			if not lang then
				return
			end
			-- no parser -> leave the ftplugin's indent alone
			if not vim.treesitter.get_parser(buf, lang, { error = false }) then
				return
			end
			-- skip treesitter entirely on huge files
			local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
			if ok and stats and stats.size > 1024 * 1024 then
				return
			end
			vim.treesitter.start(buf, lang)
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev)
				start_treesitter(ev.buf, ev.match)
			end,
		})

		local installed = require("nvim-treesitter.config").get_installed("parsers")
		local missing = vim.tbl_filter(function(p)
			return not vim.tbl_contains(installed, p)
		end, parsers)
		if #missing > 0 then
			-- install() is async: it returns before the parsers are compiled, so any
			-- buffer already open has run the FileType autocmd above and bailed out
			-- for want of a parser. Retry those buffers once the install finishes.
			require("nvim-treesitter").install(missing):await(function()
				vim.schedule(function()
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						if vim.api.nvim_buf_is_loaded(buf) then
							start_treesitter(buf, vim.bo[buf].filetype)
						end
					end
				end)
			end)
		end
	end,
}
