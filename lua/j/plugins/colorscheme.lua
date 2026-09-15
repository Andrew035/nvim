return {
	{
		enabled = false,
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("tokyonight").setup({
				style = "night",
				transparent = true,
				styles = {
					sidebars = "transparent",
					floats = "transparent",
				},
			})
			vim.cmd.colorscheme("tokyonight")
		end,
	},
	{
		enabled = false,
		"catppuccin/nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("catppuccin").setup({
				transparent_background = true,
				integrations = {
					treesitter = true,
					treesitter_context = true,
				},
			})
			vim.cmd.colorscheme("catppuccin")
		end,
	},
	{
		enabled = false,
		"sainnhe/gruvbox-material",
		lazy = false,
		priority = 1000,
		config = function()
			vim.g.gruvbox_material_enable_italic = true
			vim.g.gruvbox_material_background = "hard"
			vim.g.gruvbox_material_better_performance = 1
			vim.cmd.colorscheme("gruvbox-material")
		end,
	},
	{
		enabled = false,
		"ellisonleao/gruvbox.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("gruvbox").setup({
				bold = false,
			})
			vim.cmd.colorscheme("gruvbox")
		end,
	},
	{
		enabled = false,
		"rose-pine/neovim",
		lazy = false,
		priority = 1000,
		config = function()
			require("rose-pine").setup({
				variant = "auto",
				dark_variant = "moon",
			})
			vim.cmd.colorscheme("rose-pine")
		end,
	},
	{
		enabled = false,
		"neanias/everforest-nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("everforest").setup({
				background = "medium",
				transparent_background_level = 0,
				italics = true,
				disable_italic_comments = false,
				sign_column_background = "none",
				ui_contrast = "low",
				dim_inactive_windows = false,
				diagnostic_text_highlighter = true,
				diagnostic_virtual_text = "coloured",
				spell_foreground = false,
			})
			vim.cmd.colorscheme("everforest")
		end,
	},
	{
		enabled = false,
		"olimorris/onedarkpro.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("onedarkpro").setup({
				options = {
					transparency = true,
					lualine_transparency = true,
				},
			})
			vim.cmd.colorscheme("onedark")
		end,
	},
	{
		enabled = true,
		"Aejkatappaja/sora",
		lazy = false,
		priority = 1000,
		config = function()
			require("sora").setup({
				transparent = true,
			})
			vim.cmd.colorscheme("sora")
		end,
	},
	{
		enabled = false,
		"ramojus/mellifluous.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("mellifluous").setup({})
			vim.cmd.colorscheme("mellifluous")
		end,
	},
	{
		enabled = false,
		"olivercederborg/poimandres.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("poimandres").setup({
				disable_background = true,
				disable_float_background = false,
			})
			vim.cmd.colorscheme("poimandres")
		end,
	},
	{
		enabled = false,
		"EdenEast/nightfox.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("nightfox").setup({
				options = {
					transparent = true,
					styles = {
						comments = "italic",
					},
				},
			})
			vim.cmd.colorscheme("duskfox")
		end,
	},
}
