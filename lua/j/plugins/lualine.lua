return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = "VeryLazy",
	config = function()
		-- 1. Define the Color Palettes
		local tokyo_night_colors = {
			bg = "NONE", -- Keeps it transparent like tmux "bg=default"
			fg = "#c0caf5", -- Standard text
			green = "#9ece6a", -- Tmux session color
			blue = "#7aa2f7", -- Tmux active window color
			inactive = "#545c7e", -- Tmux inactive window / git branch color
			purple = "#bb9af7", -- Visual mode color
			red = "#f7768e", -- Replace mode color
		}

		local catppuccin_mocha_colors = {
			bg = "NONE",
			fg = "#cdd6f4",
			green = "#a6e3a1",
			blue = "#89b4fa",
			inactive = "#585b70",
			purple = "#cba6f7",
			red = "#f38ba8",
		}

		local gruvbox_colors = {
			bg = "NONE",
			fg = "#ebdbb2",
			green = "#b8bb26",
			blue = "#83a598",
			inactive = "#a89984",
			purple = "#d3869b",
			red = "#fb4934",
		}

		local onedark_colors = {
			bg = "NONE",
			fg = "#abb2bf",
			green = "#98c379",
			blue = "#61afef",
			inactive = "#5c6370",
			purple = "#c678dd",
			red = "#e06c75",
		}

		local rose_pine_moon_colors = {
			bg = "NONE",
			fg = "#e0def4",
			green = "#9ccfd8", -- Foam
			blue = "#3e8fb0", -- Pine
			inactive = "#6e6a86", -- Muted
			purple = "#c4a7e7", -- Iris
			red = "#eb6f92", -- Love
		}

		local everforest_dark_medium_colors = {
			bg = "NONE",
			fg = "#d3c6aa",
			green = "#a7c080",
			blue = "#7fbbb3",
			inactive = "#7a8478",
			purple = "#d699b6",
			red = "#e67e80",
		}

		local mellifluous_colors = {
			bg = "NONE",
			fg = "#e1e4ea",
			green = "#dfc184", -- Soft gold for Normal mode
			blue = "#c7a58c", -- Warm amber/mauve for Insert mode / active
			inactive = "#6b7080",
			purple = "#c4b1d4", -- Muted mauve for Visual mode
			red = "#d28f98", -- Soft rose for Replace mode
		}

		local poimandres_colors = {
			bg = "NONE",
			fg = "#A6ACCD", -- Primary text / gray
			green = "#5DE4C7", -- Bright mint
			blue = "#89DDFF", -- Sky blue
			inactive = "#767C9D", -- Muted gray-blue
			purple = "#FCC5E9", -- Pink accent
			red = "#D0679D", -- Hot red / magenta
		}

		local duskfox_colors = {
			bg = "NONE",
			fg = "#e0def4", -- fg1
			green = "#a3be8c",
			blue = "#569fba",
			inactive = "#63577d", -- comment
			purple = "#c4a7e7", -- magenta
			red = "#eb6f92",
		}

		local sora_colors = {
			bg = "NONE",
			fg = "#c8d0e0", -- Foreground
			green = "#90c8a0", -- Sage (Tmux session / Normal)
			blue = "#80c8e0", -- Cyan (Tmux active / Insert)
			inactive = "#8898b8", -- Steel (Muted inactive / Location)
			purple = "#b0a0d8", -- Purple (Visual)
			red = "#d0909c", -- Rose (Replace)
		}

		-- 2. Create the custom themes mapped to those colors
		local tokyo_tmux_theme = {
			normal = {
				a = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.green, gui = "bold" },
				b = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.blue, gui = "bold" },
				c = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.fg },
			},
			insert = {
				a = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.blue, gui = "bold" },
				b = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.blue, gui = "bold" },
				c = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.fg },
			},
			visual = {
				a = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.purple, gui = "bold" },
				b = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.blue, gui = "bold" },
				c = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.fg },
			},
			replace = {
				a = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.red, gui = "bold" },
				b = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.blue, gui = "bold" },
				c = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.fg },
			},
			inactive = {
				a = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.inactive },
				b = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.inactive },
				c = { bg = tokyo_night_colors.bg, fg = tokyo_night_colors.inactive },
			},
		}

		local mocha_tmux_theme = {
			normal = {
				a = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.green, gui = "bold" },
				b = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.blue, gui = "bold" },
				c = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.fg },
			},
			insert = {
				a = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.blue, gui = "bold" },
				b = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.blue, gui = "bold" },
				c = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.fg },
			},
			visual = {
				a = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.purple, gui = "bold" },
				b = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.blue, gui = "bold" },
				c = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.fg },
			},
			replace = {
				a = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.red, gui = "bold" },
				b = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.blue, gui = "bold" },
				c = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.fg },
			},
			inactive = {
				a = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.inactive },
				b = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.inactive },
				c = { bg = catppuccin_mocha_colors.bg, fg = catppuccin_mocha_colors.inactive },
			},
		}

		local gruvbox_tmux_theme = {
			normal = {
				a = { bg = gruvbox_colors.bg, fg = gruvbox_colors.green, gui = "bold" },
				b = { bg = gruvbox_colors.bg, fg = gruvbox_colors.blue, gui = "bold" },
				c = { bg = gruvbox_colors.bg, fg = gruvbox_colors.fg },
			},
			insert = {
				a = { bg = gruvbox_colors.bg, fg = gruvbox_colors.blue, gui = "bold" },
				b = { bg = gruvbox_colors.bg, fg = gruvbox_colors.blue, gui = "bold" },
				c = { bg = gruvbox_colors.bg, fg = gruvbox_colors.fg },
			},
			visual = {
				a = { bg = gruvbox_colors.bg, fg = gruvbox_colors.purple, gui = "bold" },
				b = { bg = gruvbox_colors.bg, fg = gruvbox_colors.blue, gui = "bold" },
				c = { bg = gruvbox_colors.bg, fg = gruvbox_colors.fg },
			},
			replace = {
				a = { bg = gruvbox_colors.bg, fg = gruvbox_colors.red, gui = "bold" },
				b = { bg = gruvbox_colors.bg, fg = gruvbox_colors.blue, gui = "bold" },
				c = { bg = gruvbox_colors.bg, fg = gruvbox_colors.fg },
			},
			inactive = {
				a = { bg = gruvbox_colors.bg, fg = gruvbox_colors.inactive },
				b = { bg = gruvbox_colors.bg, fg = gruvbox_colors.inactive },
				c = { bg = gruvbox_colors.bg, fg = gruvbox_colors.inactive },
			},
		}

		local onedark_tmux_theme = {
			normal = {
				a = { bg = onedark_colors.bg, fg = onedark_colors.green, gui = "bold" },
				b = { bg = onedark_colors.bg, fg = onedark_colors.blue, gui = "bold" },
				c = { bg = onedark_colors.bg, fg = onedark_colors.fg },
			},
			insert = {
				a = { bg = onedark_colors.bg, fg = onedark_colors.blue, gui = "bold" },
				b = { bg = onedark_colors.bg, fg = onedark_colors.blue, gui = "bold" },
				c = { bg = onedark_colors.bg, fg = onedark_colors.fg },
			},
			visual = {
				a = { bg = onedark_colors.bg, fg = onedark_colors.purple, gui = "bold" },
				b = { bg = onedark_colors.bg, fg = onedark_colors.blue, gui = "bold" },
				c = { bg = onedark_colors.bg, fg = onedark_colors.fg },
			},
			replace = {
				a = { bg = onedark_colors.bg, fg = onedark_colors.red, gui = "bold" },
				b = { bg = onedark_colors.bg, fg = onedark_colors.blue, gui = "bold" },
				c = { bg = onedark_colors.bg, fg = onedark_colors.fg },
			},
			inactive = {
				a = { bg = onedark_colors.bg, fg = onedark_colors.inactive },
				b = { bg = onedark_colors.bg, fg = onedark_colors.inactive },
				c = { bg = onedark_colors.bg, fg = onedark_colors.inactive },
			},
		}

		local rose_pine_moon_tmux_theme = {
			normal = {
				a = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.green, gui = "bold" },
				b = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.blue, gui = "bold" },
				c = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.fg },
			},
			insert = {
				a = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.blue, gui = "bold" },
				b = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.blue, gui = "bold" },
				c = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.fg },
			},
			visual = {
				a = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.purple, gui = "bold" },
				b = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.blue, gui = "bold" },
				c = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.fg },
			},
			replace = {
				a = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.red, gui = "bold" },
				b = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.blue, gui = "bold" },
				c = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.fg },
			},
			inactive = {
				a = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.inactive },
				b = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.inactive },
				c = { bg = rose_pine_moon_colors.bg, fg = rose_pine_moon_colors.inactive },
			},
		}

		local everforest_tmux_theme = {
			normal = {
				a = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.green, gui = "bold" },
				b = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.blue, gui = "bold" },
				c = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.fg },
			},
			insert = {
				a = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.blue, gui = "bold" },
				b = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.blue, gui = "bold" },
				c = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.fg },
			},
			visual = {
				a = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.purple, gui = "bold" },
				b = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.blue, gui = "bold" },
				c = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.fg },
			},
			replace = {
				a = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.red, gui = "bold" },
				b = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.blue, gui = "bold" },
				c = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.fg },
			},
			inactive = {
				a = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.inactive },
				b = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.inactive },
				c = { bg = everforest_dark_medium_colors.bg, fg = everforest_dark_medium_colors.inactive },
			},
		}

		local mellifluous_tmux_theme = {
			normal = {
				a = { bg = mellifluous_colors.bg, fg = mellifluous_colors.green, gui = "bold" },
				b = { bg = mellifluous_colors.bg, fg = mellifluous_colors.blue, gui = "bold" },
				c = { bg = mellifluous_colors.bg, fg = mellifluous_colors.fg },
			},
			insert = {
				a = { bg = mellifluous_colors.bg, fg = mellifluous_colors.blue, gui = "bold" },
				b = { bg = mellifluous_colors.bg, fg = mellifluous_colors.blue, gui = "bold" },
				c = { bg = mellifluous_colors.bg, fg = mellifluous_colors.fg },
			},
			visual = {
				a = { bg = mellifluous_colors.bg, fg = mellifluous_colors.purple, gui = "bold" },
				b = { bg = mellifluous_colors.bg, fg = mellifluous_colors.blue, gui = "bold" },
				c = { bg = mellifluous_colors.bg, fg = mellifluous_colors.fg },
			},
			replace = {
				a = { bg = mellifluous_colors.bg, fg = mellifluous_colors.red, gui = "bold" },
				b = { bg = mellifluous_colors.bg, fg = mellifluous_colors.blue, gui = "bold" },
				c = { bg = mellifluous_colors.bg, fg = mellifluous_colors.fg },
			},
			inactive = {
				a = { bg = mellifluous_colors.bg, fg = mellifluous_colors.inactive },
				b = { bg = mellifluous_colors.bg, fg = mellifluous_colors.inactive },
				c = { bg = mellifluous_colors.bg, fg = mellifluous_colors.inactive },
			},
		}

		local poimandres_tmux_theme = {
			normal = {
				a = { bg = poimandres_colors.bg, fg = poimandres_colors.green, gui = "bold" },
				b = { bg = poimandres_colors.bg, fg = poimandres_colors.blue, gui = "bold" },
				c = { bg = poimandres_colors.bg, fg = poimandres_colors.fg },
			},
			insert = {
				a = { bg = poimandres_colors.bg, fg = poimandres_colors.blue, gui = "bold" },
				b = { bg = poimandres_colors.bg, fg = poimandres_colors.blue, gui = "bold" },
				c = { bg = poimandres_colors.bg, fg = poimandres_colors.fg },
			},
			visual = {
				a = { bg = poimandres_colors.bg, fg = poimandres_colors.purple, gui = "bold" },
				b = { bg = poimandres_colors.bg, fg = poimandres_colors.blue, gui = "bold" },
				c = { bg = poimandres_colors.bg, fg = poimandres_colors.fg },
			},
			replace = {
				a = { bg = poimandres_colors.bg, fg = poimandres_colors.red, gui = "bold" },
				b = { bg = poimandres_colors.bg, fg = poimandres_colors.blue, gui = "bold" },
				c = { bg = poimandres_colors.bg, fg = poimandres_colors.fg },
			},
			inactive = {
				a = { bg = poimandres_colors.bg, fg = poimandres_colors.inactive },
				b = { bg = poimandres_colors.bg, fg = poimandres_colors.inactive },
				c = { bg = poimandres_colors.bg, fg = poimandres_colors.inactive },
			},
		}

		local duskfox_tmux_theme = {
			normal = {
				a = { bg = duskfox_colors.bg, fg = duskfox_colors.green, gui = "bold" },
				b = { bg = duskfox_colors.bg, fg = duskfox_colors.blue, gui = "bold" },
				c = { bg = duskfox_colors.bg, fg = duskfox_colors.fg },
			},
			insert = {
				a = { bg = duskfox_colors.bg, fg = duskfox_colors.blue, gui = "bold" },
				b = { bg = duskfox_colors.bg, fg = duskfox_colors.blue, gui = "bold" },
				c = { bg = duskfox_colors.bg, fg = duskfox_colors.fg },
			},
			visual = {
				a = { bg = duskfox_colors.bg, fg = duskfox_colors.purple, gui = "bold" },
				b = { bg = duskfox_colors.bg, fg = duskfox_colors.blue, gui = "bold" },
				c = { bg = duskfox_colors.bg, fg = duskfox_colors.fg },
			},
			replace = {
				a = { bg = duskfox_colors.bg, fg = duskfox_colors.red, gui = "bold" },
				b = { bg = duskfox_colors.bg, fg = duskfox_colors.blue, gui = "bold" },
				c = { bg = duskfox_colors.bg, fg = duskfox_colors.fg },
			},
			inactive = {
				a = { bg = duskfox_colors.bg, fg = duskfox_colors.inactive },
				b = { bg = duskfox_colors.bg, fg = duskfox_colors.inactive },
				c = { bg = duskfox_colors.bg, fg = duskfox_colors.inactive },
			},
		}

		local sora_tmux_theme = {
			normal = {
				a = { bg = sora_colors.bg, fg = sora_colors.green, gui = "bold" },
				b = { bg = sora_colors.bg, fg = sora_colors.blue, gui = "bold" },
				c = { bg = sora_colors.bg, fg = sora_colors.fg },
			},
			insert = {
				a = { bg = sora_colors.bg, fg = sora_colors.blue, gui = "bold" },
				b = { bg = sora_colors.bg, fg = sora_colors.blue, gui = "bold" },
				c = { bg = sora_colors.bg, fg = sora_colors.fg },
			},
			visual = {
				a = { bg = sora_colors.bg, fg = sora_colors.purple, gui = "bold" },
				b = { bg = sora_colors.bg, fg = sora_colors.blue, gui = "bold" },
				c = { bg = sora_colors.bg, fg = sora_colors.fg },
			},
			replace = {
				a = { bg = sora_colors.bg, fg = sora_colors.red, gui = "bold" },
				b = { bg = sora_colors.bg, fg = sora_colors.blue, gui = "bold" },
				c = { bg = sora_colors.bg, fg = sora_colors.fg },
			},
			inactive = {
				a = { bg = sora_colors.bg, fg = sora_colors.inactive },
				b = { bg = sora_colors.bg, fg = sora_colors.inactive },
				c = { bg = sora_colors.bg, fg = sora_colors.inactive },
			},
		}

		-- 3. Set Active Theme here for easy switching
		local active_colors = sora_colors
		local active_theme = sora_tmux_theme

		vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE" })
		vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "NONE" })

		-- 4. Apply the theme and structure the sections
		require("lualine").setup({
			options = {
				theme = active_theme,
				component_separators = "",
				section_separators = "",
				globalstatus = true, -- Highly recommended to maintain the single-bar tmux aesthetic
			},
			sections = {
				lualine_a = {
					{
						"mode",
						fmt = function(str)
							return str:lower() -- Lowercase matches the tmux session name vibe
						end,
					},
				},
				lualine_b = {
					{
						"filetype",
						icon_only = true,
						colored = true,
						padding = { left = 1, right = 0 }, -- Removes space between the icon and filename
					},
					{
						"filename",
						file_status = true,
						path = 0,
						symbols = {
							modified = " ●",
							readonly = " ",
							unnamed = "[No Name]",
						},
						padding = { left = 0, right = 1 }, -- Removes space on the left to sit flush with the icon
					},
				},
				lualine_c = {},
				lualine_x = {
					{
						"diff",
						symbols = { added = "✚ ", modified = "● ", removed = "✖ " },
						diff_color = {
							added = { fg = active_colors.green },
							modified = { fg = active_colors.blue },
							removed = { fg = active_colors.red },
						},
						color = { bg = nil }, -- Keeps the background transparent
					},
				},
				lualine_y = {
					{
						"branch",
						color = { fg = active_colors.purple, bg = "NONE" },
						icon = "", -- Leave empty to mirror the bare 'git rev-parse' in your tmux config
					},
				},
				lualine_z = {
					{
						"location",
						color = { fg = active_colors.inactive, bg = "NONE" },
						icon = "",
					},
				},
			},
		})
	end,
}
