return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = "VeryLazy",
	config = function()
		local theme = require("j.theme")

		-- Component color that follows the active colorscheme.
		local function fg(key)
			return function()
				return { fg = theme.palette()[key], bg = "NONE" }
			end
		end

		-- Hunk counts straight out of gitsigns' buffer variable. Without a
		-- `source`, lualine's diff component spawns `git diff` to recount on
		-- refresh; with it the numbers are already in memory and cost nothing.
		local function diff_source()
			local gs = vim.b.gitsigns_status_dict
			if gs then
				return { added = gs.added, modified = gs.changed, removed = gs.removed }
			end
		end

		require("lualine").setup({
			options = {
				-- A function, not a table: lualine re-runs setup() on ColorScheme
				-- and re-evaluates this, so the bar always matches the scheme.
				theme = theme.lualine_theme,
				component_separators = "",
				section_separators = "",
				globalstatus = true,
			},
			sections = {
				lualine_a = {
					{ "mode", fmt = string.lower },
				},
				lualine_b = {
					{
						"filetype",
						icon_only = true,
						colored = true,
						padding = { left = 1, right = 0 },
					},
					{
						"filename",
						file_status = true,
						path = 0,
						symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" },
						padding = { left = 0, right = 1 },
					},
				},
				lualine_c = {},
				lualine_x = {
					-- No diff_color: lualine derives added/modified/removed from the
					-- scheme's GitSigns*/Diff* groups, so it tracks the theme for free.
					{
						"diff",
						source = diff_source,
						symbols = { added = "✚ ", modified = "● ", removed = "✖ " },
					},
				},
				lualine_y = {
					{ "branch", color = fg("purple"), icon = "" },
				},
				lualine_z = {
					{ "location", color = fg("inactive"), icon = "" },
				},
			},
		})
	end,
}
