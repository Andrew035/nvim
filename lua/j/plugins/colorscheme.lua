-- Every colorscheme is installed but lazy-loaded: only the one you're actually
-- using gets loaded, and :Theme can switch to any of the others instantly.
-- lazy.nvim loads the right plugin on ColorSchemePre, so `config` (setup) always
-- runs before the scheme is sourced.
--
-- Do NOT call vim.cmd.colorscheme in here -- lua/j/theme.lua owns that.
return {
	{
		"rebelot/kanagawa.nvim",
		lazy = true,
		config = function()
			require("kanagawa").setup({
				compile = false,
				undercurl = true,
				commentStyle = { italic = true },
				keywordStyle = { italic = true },
				statementStyle = { bold = true },
				transparent = false,
				terminalColors = true,
				colors = { theme = { all = { ui = { bg_gutter = "none" } } } },
				theme = "wave",
				background = { dark = "wave", light = "lotus" },
			})
		end,
	},
	{
		"folke/tokyonight.nvim",
		lazy = true,
		config = function()
			require("tokyonight").setup({
				style = "night",
				transparent = false,
			})
		end,
	},
	{
		"catppuccin/nvim",
		lazy = true,
		config = function()
			require("catppuccin").setup({
				transparent_background = false,
				integrations = { treesitter = true, treesitter_context = true },
			})
		end,
	},
	{
		"rose-pine/neovim",
		lazy = true,
		config = function()
			require("rose-pine").setup({ variant = "auto", dark_variant = "moon" })
		end,
	},
	{
		"neanias/everforest-nvim",
		lazy = true,
		config = function()
			require("everforest").setup({
				background = "medium",
				transparent_background_level = 0,
				italics = true,
				sign_column_background = "none",
				ui_contrast = "low",
				diagnostic_text_highlighter = true,
				diagnostic_virtual_text = "coloured",
				spell_foreground = false,
			})
		end,
	},
	{
		"ellisonleao/gruvbox.nvim",
		lazy = true,
		config = function()
			require("gruvbox").setup({ bold = false, transparent_mode = false })
		end,
	},
	{
		"sainnhe/gruvbox-material",
		lazy = true,
		config = function()
			vim.g.gruvbox_material_enable_italic = true
			vim.g.gruvbox_material_background = "hard"
			vim.g.gruvbox_material_better_performance = 1
			vim.g.gruvbox_material_transparent_background = 0
		end,
	},
	{
		"olimorris/onedarkpro.nvim",
		lazy = true,
		config = function()
			require("onedarkpro").setup({
				options = { transparency = false, lualine_transparency = false },
			})
		end,
	},
	{
		"EdenEast/nightfox.nvim",
		lazy = true,
		config = function()
			require("nightfox").setup({
				options = { transparent = false, styles = { comments = "italic" } },
			})
		end,
	},
	{
		"olivercederborg/poimandres.nvim",
		lazy = true,
		config = function()
			require("poimandres").setup({ disable_background = false })
		end,
	},
	{
		"ramojus/mellifluous.nvim",
		lazy = true,
		config = function()
			require("mellifluous").setup({})
		end,
	},
	{
		"Aejkatappaja/cendre",
		lazy = true,
		config = function()
			require("cendre").setup({
				background = "hard", -- "hard" | "medium" | "soft"
				transparent = false,
				italic_comments = true,
			})
		end,
	},
	{
		"craftzdog/solarized-osaka.nvim",
		lazy = true,
		config = function()
			require("solarized-osaka").setup({
				transparent = false,
				styles = { comments = { italic = true }, keywords = { italic = true } },
			})
		end,
	},
	{
		-- Plain vimscript scheme (no setup).
		"haishanh/night-owl.vim",
		lazy = true,
	},
	{
		-- Plain vimscript scheme (no setup).
		"nordtheme/vim",
		name = "nord",
		lazy = true,
	},
	{
		"Aejkatappaja/sora",
		lazy = true,
		config = function()
			require("sora").setup({ transparent = false })
		end,
	},
	{
		"Mofiqul/vscode.nvim",
		lazy = true,
		config = function()
			require("vscode").setup({
				style = "dark",
				transparent = false,
				italic_comments = true,
			})
		end,
	},
	{
		-- Light-only. Sets `background = "light"` itself when sourced.
		"ntk148v/lauds",
		lazy = true,
		config = function()
			require("lauds").setup({ transparent = false })
		end,
	},
	{
		-- Light-only, plain vimscript scheme (no setup). Sets `background = "light"`.
		"yorickpeterse/vim-paper",
		lazy = true,
	},
}
