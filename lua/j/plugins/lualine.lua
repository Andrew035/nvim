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
