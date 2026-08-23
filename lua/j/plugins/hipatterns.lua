return {
	"nvim-mini/mini.hipatterns",
	recommended = true,
	desc = "Highlight colors in your code. Also includes Tailwind CSS support.",
	opts = function()
		local hi = require("mini.hipatterns")
		return {
			tailwind = {
				enabled = true,
				ft = {
					"astro",
					"css",
					"heex",
					"html",
					"html-eex",
					"javascript",
					"javascriptreact",
					"rust",
					"svelte",
					"typescript",
					"typescriptreact",
					"vue",
				},
				style = "full",
			},
			highlighters = {
				hex_color = hi.gen_highlighter.hex_color({ priority = 2000 }),
				shorthand = {
					pattern = "()#%x%x%x()%f[^%x%w]",
					group = function(_, _, data)
						local match = data.full_match
						if match == "#add" then
							return
						end
						local r, g, b = match:sub(2, 2), match:sub(3, 3), match:sub(4, 4)
						local hex_color = "#" .. r .. r .. g .. g .. b .. b
						return hi.compute_hex_color_group(hex_color, "bg")
					end,
					extmark_opts = { priority = 2000 },
				},
			},
		}
	end,
	config = function(_, opts)
		-- 1. Define the highlight cache that was missing
		local hl_cache = {}

		-- 2. Define the Tailwind color palette that was missing.
		-- Note: You will need to populate this with the full Tailwind palette
		-- for all colors to work. Here are a few examples to get it running:
		local tailwind_colors = {
			slate = { [100] = "f1f5f9", [500] = "64748b", [900] = "0f172a", [950] = "020617" },
			red = { [100] = "fee2e2", [500] = "ef4444", [900] = "7f1d1d", [950] = "450a0a" },
			blue = { [100] = "dbeafe", [500] = "3b82f6", [900] = "1e3a8a", [950] = "172554" },
		}

		if type(opts.tailwind) == "table" and opts.tailwind.enabled then
			-- reset hl groups when colorscheme changes
			vim.api.nvim_create_autocmd("ColorScheme", {
				callback = function()
					hl_cache = {}
				end,
			})
			opts.highlighters.tailwind = {
				pattern = function()
					if not vim.tbl_contains(opts.tailwind.ft, vim.bo.filetype) then
						return
					end
					if opts.tailwind.style == "full" then
						return "%f[%w:-]()[%w:-]+%-[a-z%-]+%-%d+()%f[^%w:-]"
					elseif opts.tailwind.style == "compact" then
						return "%f[%w:-][%w:-]+%-()[a-z%-]+%-%d+()%f[^%w:-]"
					end
				end,
				group = function(_, _, m)
					local match = m.full_match
					local color, shade = match:match("[%w-]+%-([a-z%-]+)%-(%d+)")
					shade = tonumber(shade)

					-- Fetch from our local color palette instead of 'M.colors'
					local bg = vim.tbl_get(tailwind_colors, color, shade)
					if bg then
						local hl = "MiniHipatternsTailwind" .. color .. shade

						-- Check our local cache instead of 'M.hl'
						if not hl_cache[hl] then
							hl_cache[hl] = true
							local bg_shade = shade == 500 and 950 or shade < 500 and 900 or 100
							-- Fallback to white/black if the fg shade isn't in our partial table
							local fg = vim.tbl_get(tailwind_colors, color, bg_shade)
								or (shade < 500 and "000000" or "ffffff")
							vim.api.nvim_set_hl(0, hl, { bg = "#" .. bg, fg = "#" .. fg })
						end
						return hl
					end
				end,
				extmark_opts = { priority = 2000 },
			}
		end
		require("mini.hipatterns").setup(opts)
	end,
}
