return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPost", "BufNewFile", "BufWritePost" },
	config = function()
		local lint = require("lint")

		lint.linters_by_ft = {
			sql = { "sqlfluff" },
		}

		-- sqlfluff refuses to run without a dialect. A project's .sqlfluff wins;
		-- otherwise fall back to postgres (matching postgres_lsp/pg_format) and
		-- skip the layout/capitalisation rules, which pg_format owns -- without
		-- that, every save would format the file into fresh lint warnings.
		-- A function linter is re-evaluated on every run, so the lookup follows
		-- whichever buffer is being linted.
		local sqlfluff = lint.linters.sqlfluff
		lint.linters.sqlfluff = function()
			local linter = vim.deepcopy(sqlfluff)
			if #vim.fs.find(".sqlfluff", { upward = true, path = vim.fn.expand("%:p:h") }) == 0 then
				-- before the trailing "-" (read from stdin)
				table.remove(linter.args)
				vim.list_extend(linter.args, {
					"--dialect",
					"postgres",
					"--exclude-rules",
					"layout,capitalisation",
					"-",
				})
			end
			return linter
		end

		vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
			group = vim.api.nvim_create_augroup("j_lint", { clear = true }),
			callback = function()
				lint.try_lint()
			end,
		})
		lint.try_lint()
	end,
}
