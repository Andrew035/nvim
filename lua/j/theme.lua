-- Single source of truth for colorschemes.
--
--   * M.themes            every scheme you can switch to (name = :colorscheme name)
--   * :Theme [name]       switch instantly; remembered across restarts
--   * :ThemeToggle / ;T   flip between your last dark and last light scheme
--   * :ThemeTransparent   toggle a see-through background (any scheme); remembered
--   * lualine reads its palette from here, so there is nothing to keep in sync
--
-- Adding a scheme = one line in lua/j/plugins/colorscheme.lua + one line in M.themes.

local M = {}

local state_dir = vim.fn.stdpath("state")
local state_file = state_dir .. "/colorscheme.txt"
-- Last scheme used in each mode, so :ThemeToggle returns to it.
local mode_file = {
	dark = state_dir .. "/colorscheme-dark.txt",
	light = state_dir .. "/colorscheme-light.txt",
}

M.default = "kanagawa"

-- Order here is the picker order for schemes you have never chosen; ones you
-- have chosen are listed first, most recent at the top (see M.ordered).
M.themes = {
	"kanagawa",
	"tokyonight",
	"catppuccin",
	"rose-pine",
	"everforest",
	"gruvbox",
	"gruvbox-material",
	"onedark",
	"duskfox",
	"poimandres",
	"mellifluous",
	"sora",
	"cendre",
	"solarized-osaka",
	"night-owl",
	"nord",
	"vscode",
	"lauds",
	"paper",
}

-- Schemes in M.themes that are light. Everything else is dark. The first of
-- each is what :ThemeToggle falls back to before you've picked one.
M.light = { "lauds", "paper" }
M.default_light = "lauds"

-- Statusline colors are derived from the active colorscheme's own highlight
-- groups (see M.palette). Only list a scheme here if the derived result looks
-- wrong; anything you omit is still derived.
M.overrides = {
	-- Function/String are both green in these, so the derived normal and insert
	-- modes would be identical. Same for Statement vs DiagnosticError.
	everforest = { green = "#a7c080", blue = "#7fbbb3", purple = "#d699b6", red = "#e67e80" },
	gruvbox = { green = "#b8bb26", blue = "#83a598", purple = "#d3869b", red = "#fb4934" },
	["gruvbox-material"] = { green = "#a9b665", blue = "#7daea3", purple = "#d3869b", red = "#ea6962" },
	-- rose-pine's String is gold and Statement is pine; use foam/pine/iris/love.
	["rose-pine"] = { green = "#9ccfd8", blue = "#3e8fb0", purple = "#c4a7e7", red = "#eb6f92" },
	-- DiagnosticError is a harsh pure/bright red in these two.
	catppuccin = { red = "#f38ba8" },
	kanagawa = { red = "#c34043" }, -- autumnRed instead of samuraiRed
	mellifluous = { green = "#dfc184", blue = "#c7a58c", purple = "#c4b1d4", red = "#d28f98" },
	poimandres = { green = "#5DE4C7", blue = "#89DDFF", purple = "#FCC5E9", red = "#D0679D" },
	-- Five warm pigments and no violet among them, so Statement (cinder) and
	-- DiagnosticError are both red-pink. Borrow potassium, the theme's own
	-- ANSI slot 13, for visual mode.
	cendre = { purple = "#a692cd" },
	-- Statement is solarized green and LineNr a muddy brown; use the
	-- classic green/blue/violet/red accents and base01 for borders.
	["solarized-osaka"] = {
		green = "#859900",
		blue = "#268bd2",
		purple = "#6c71c4",
		red = "#dc322f",
		border = "#586e75",
	},
	-- Defines neither Function nor Diagnostic*, so neovim's stock cyan and
	-- pink leak through; LineNr is a flat #444444.
	["night-owl"] = { green = "#addb67", blue = "#82aaff", purple = "#c792ea", red = "#ef5350", border = "#5f7e97" },
	-- Use Aurora green/red, Frost blue, Aurora purple, and nord3 for borders.
	nord = { green = "#a3be8c", blue = "#81a1c1", purple = "#b48ead", red = "#bf616a", border = "#4c566a" },
	-- String is orange and Function yellow; use the familiar VS Code
	-- teal/blue/magenta instead.
	vscode = { green = "#4ec9b0", blue = "#569cd6", purple = "#c586c0", red = "#f44747" },
	-- Keywords are grey and Function orange; use mint/orange/purple, and
	-- the theme's own border color rather than the dark LineNr grey.
	lauds = { green = "#147A65", blue = "#B45A20", purple = "#7264A8", red = "#C1503F", border = "#D6D0C4" },
	-- Nearly monochrome: Function/Statement/LineNr are all black. Use the
	-- theme's own accents, and lgrey2 (its VertSplit) for borders.
	paper = { green = "#216609", blue = "#1e6fcc", purple = "#5c21a5", red = "#cc3e28", border = "#bfbcaf" },
}

---------------------------------------------------------------------------
-- persistence
---------------------------------------------------------------------------

--- "light" or "dark".
function M.mode(name)
	return vim.tbl_contains(M.light, name) and "light" or "dark"
end

local function read_theme(file, fallback)
	local f = io.open(file, "r")
	if f then
		local name = vim.trim(f:read("*l") or "")
		f:close()
		if vim.tbl_contains(M.themes, name) then
			return name
		end
	end
	return fallback
end

local function write_theme(file, name)
	local f = io.open(file, "w")
	if f then
		f:write(name)
		f:close()
	end
end

function M.current()
	return read_theme(state_file, M.default)
end

--- The scheme :ThemeToggle switches to for `mode`.
function M.last(mode)
	local fallback = mode == "light" and M.default_light or M.default
	local name = read_theme(mode_file[mode], fallback)
	-- Guard against a hand-edited file naming a scheme of the other mode.
	return M.mode(name) == mode and name or fallback
end

-- Every scheme you've switched to, most recent first, so the picker can list
-- your favourites at the top.
local recent_file = state_dir .. "/colorscheme-recent.txt"

local function read_recent()
	if vim.fn.filereadable(recent_file) == 0 then
		return {}
	end
	local seen, list = {}, {}
	for _, line in ipairs(vim.fn.readfile(recent_file)) do
		local name = vim.trim(line)
		if vim.tbl_contains(M.themes, name) and not seen[name] then
			seen[name] = true
			table.insert(list, name)
		end
	end
	return list
end

--- M.themes reordered: most recently chosen first, the rest in M.themes order.
function M.ordered()
	local list = read_recent()
	for _, name in ipairs(M.themes) do
		if not vim.tbl_contains(list, name) then
			table.insert(list, name)
		end
	end
	return list
end

local function remember(name)
	write_theme(state_file, name)
	write_theme(mode_file[M.mode(name)], name)
	local recent = vim.tbl_filter(function(t)
		return t ~= name
	end, read_recent())
	table.insert(recent, 1, name)
	vim.fn.writefile(recent, recent_file)
end

---------------------------------------------------------------------------
-- transparency
---------------------------------------------------------------------------

-- Done generically, by stripping the background off these groups after every
-- ColorScheme, rather than through each scheme's own `transparent` option:
-- those only take effect in setup(), which lazy.nvim runs once per session.
-- Floats and popups keep their background so they stay readable.
local transparent_file = state_dir .. "/colorscheme-transparent.txt"
local transparent_groups = {
	"Normal",
	"NormalNC",
	"SignColumn",
	"FoldColumn",
	"LineNr",
	"CursorLineNr",
	"EndOfBuffer",
	"StatusLine",
	"StatusLineNC",
	"TabLine",
	"TabLineFill",
	"WinSeparator",
	"VertSplit",
	"MsgArea",
	"GitSignsAdd",
	"GitSignsChange",
	"GitSignsDelete",
	"NvimTreeNormal",
	"NvimTreeNormalNC",
	"NvimTreeEndOfBuffer",
	"NvimTreeWinSeparator",
}

function M.transparent()
	return vim.fn.filereadable(transparent_file) == 1
end

local function clear_backgrounds()
	for _, group in ipairs(transparent_groups) do
		local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
		if ok and hl and hl.bg then
			hl.bg = nil
			if hl.ctermbg then
				hl.ctermbg = nil
			end
			vim.api.nvim_set_hl(0, group, hl)
		end
	end
end

--- Turn the transparent background on or off (flips it when `on` is nil).
function M.set_transparent(on)
	if on == nil then
		on = not M.transparent()
	end
	if on then
		vim.fn.writefile({}, transparent_file)
	else
		vim.fn.delete(transparent_file)
	end
	-- Re-source the scheme: restores the backgrounds when turning it off, and
	-- the ColorScheme autocmd strips them again when turning it on.
	M.set(M.active(), false)
	M.sync_ghostty_transparency(on)
	vim.notify("transparent background " .. (on and "on" or "off"))
end

---------------------------------------------------------------------------
-- palette (derived from whatever colorscheme is active right now)
---------------------------------------------------------------------------

local function hl_color(group, key, fallback)
	local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
	if ok and hl and hl[key] then
		return string.format("#%06x", hl[key])
	end
	return fallback
end

local function hl_fg(group, fallback)
	return hl_color(group, "fg", fallback)
end

--- Which entry of M.themes is active. Not always vim.g.colors_name: tokyonight
--- reports "tokyonight-night", for instance.
function M.active()
	local cs = vim.g.colors_name or ""
	if vim.tbl_contains(M.themes, cs) then
		return cs
	end
	for _, name in ipairs(M.themes) do
		if cs:find(name, 1, true) == 1 then
			return name
		end
	end
	return cs
end

local cache = nil

--- Colors for the statusline, read out of the active colorscheme.
--- Cached; invalidated on every ColorScheme.
function M.palette()
	if cache then
		return cache
	end
	local p = {
		bg = "NONE",
		fg = hl_fg("Normal", "#c0caf5"),
		green = hl_fg("String", "#9ece6a"), -- normal mode
		blue = hl_fg("Function", "#7aa2f7"), -- insert mode / section b
		purple = hl_fg("Statement", "#bb9af7"), -- visual mode / branch
		red = hl_fg("DiagnosticError", "#f7768e"), -- replace mode
		inactive = hl_fg("Comment", "#545c7e"),
		-- only used by the generated tmux theme
		-- LineNr, not WinSeparator: the latter is near-black in half these
		-- schemes and near-white in poimandres.
		border = hl_fg("LineNr", "#3b4261"),
		selection = hl_color("Visual", "bg", "#283457"),
	}
	cache = vim.tbl_extend("force", p, M.overrides[M.active()] or {})
	return cache
end

--- lualine theme built from the palette. Pass this *function* to
--- lualine's `options.theme` so it re-evaluates on every ColorScheme.
function M.lualine_theme()
	local c = M.palette()
	local function seg(fg, bold)
		return { bg = c.bg, fg = fg, gui = bold and "bold" or nil }
	end
	local function mode(accent)
		return { a = seg(accent, true), b = seg(c.blue, true), c = seg(c.fg) }
	end
	return {
		normal = mode(c.green),
		insert = mode(c.blue),
		visual = mode(c.purple),
		replace = mode(c.red),
		inactive = { a = seg(c.inactive), b = seg(c.inactive), c = seg(c.inactive) },
	}
end

---------------------------------------------------------------------------
-- terminal sync (tmux + ghostty)
---------------------------------------------------------------------------

-- Ghostty theme names differ from the neovim ones, so they need a map.
-- `ghostty +list-themes` shows what's available; lowercase names are your own
-- files in ~/.config/ghostty/themes and are preferred over the bundled ones,
-- which are less well tuned (the bundled Kanagawa Wave, for instance, has a
-- washed-out selection color).
-- Variants are chosen to match the neovim side: rose-pine moon, everforest
-- medium, gruvbox-material hard, tokyonight night.
M.ghostty = {
	kanagawa = "kanagawa-wave",
	tokyonight = "tokyonight",
	catppuccin = "Catppuccin Mocha",
	["rose-pine"] = "rose-pine-moon",
	everforest = "everforest-dark-medium",
	gruvbox = "Gruvbox Dark",
	["gruvbox-material"] = "gruvbox-material-hard-dark",
	onedark = "onedarkpro",
	duskfox = "duskfox",
	poimandres = "Poimandres",
	mellifluous = "Mellifluous",
	sora = "sora",
	cendre = "cendre",
	["solarized-osaka"] = "solarized-osaka",
	["night-owl"] = "Night Owl",
	nord = "Nord",
	vscode = "Dark Modern",
	lauds = "lauds",
	paper = "paper",
}

local tmux_conf = vim.fn.expand("~/.tmux/current-theme.conf")
local ghostty_conf = vim.fn.expand("~/.config/ghostty/config")

--- The tmux status line, generated from the same palette lualine uses.
function M.tmux_theme()
	local c = M.palette()
	return {
		"# Generated by ~/.config/nvim/lua/j/theme.lua on every :Theme switch.",
		"# Do not edit by hand.",
		"",
		'set -g status-style "bg=default fg=' .. c.fg .. '"',
		"set -g status-position bottom",
		"set -g status-justify left",
		"set -g status-left-length 200",
		"set -g status-right-length 150",
		"",
		"# session name: green normally, purple while the prefix is held",
		'set -g status-left "#[fg=#{?client_prefix,' .. c.purple .. "," .. c.green .. '},bold] #{session_name} "',
		'set -g status-right "#[fg=' .. c.fg .. ',bg=default] %m-%d %I:%M "',
		"",
		'set -g window-status-format "#[fg='
			.. c.inactive
			.. ',bg=default][#{window_index}]#{window_name}#{window_flags} "',
		'set -g window-status-current-format "#[fg='
			.. c.blue
			.. ',bg=default,bold][#{window_index}]#{window_name}#{window_flags} "',
		'set -g window-status-last-style "fg=' .. c.fg .. ',bg=default"',
		'set -g window-status-activity-style "fg=' .. c.red .. ',bg=default"',
		"",
		'set -g pane-border-style "fg=' .. c.border .. '"',
		'set -g pane-active-border-style "fg=' .. c.blue .. '"',
		"",
		'set -g message-style "bg=default fg=' .. c.blue .. ',bold"',
		'set -g message-command-style "bg=default fg=' .. c.blue .. ',bold"',
		"",
		'set -g mode-style "bg=' .. c.selection .. " fg=" .. c.fg .. '"',
	}
end

local function sync_tmux()
	vim.fn.mkdir(vim.fn.fnamemodify(tmux_conf, ":h"), "p")
	vim.fn.writefile(M.tmux_theme(), tmux_conf)
	-- Applies to the running server immediately; a no-op failure if none exists.
	if vim.fn.executable("tmux") == 1 then
		vim.system({ "tmux", "source-file", tmux_conf })
	end
end

--- Rewrite `key = value` lines in the ghostty config and tell it to reload.
local function ghostty_set(settings)
	if vim.fn.filereadable(ghostty_conf) == 0 then
		return
	end

	local lines = vim.fn.readfile(ghostty_conf)
	for key, value in pairs(settings) do
		local replaced = false
		local pattern = "^%s*" .. vim.pesc(key) .. "%s*="
		for i, line in ipairs(lines) do
			-- only the active (uncommented) line
			if line:match(pattern) then
				lines[i] = key .. " = " .. value
				replaced = true
				break
			end
		end
		if not replaced then
			table.insert(lines, key .. " = " .. value)
		end
	end
	vim.fn.writefile(lines, ghostty_conf)

	-- Ghostty reloads its config on SIGUSR2 and re-colors open windows.
	vim.system({ "pkill", "-USR2", "-x", "ghostty" })
end

local function sync_ghostty(name)
	local want = M.ghostty[name]
	if want then
		ghostty_set({ theme = want })
	end
end

-- Ghostty's side of :ThemeTransparent. neovim and tmux only stop painting a
-- background; this is what actually makes the window see-through.
-- On macOS ghostty only picks up a change *from* opacity 1 after a full
-- restart (the window is created opaque); changes after that reload live.
M.ghostty_transparent = { ["background-opacity"] = "0.85", ["background-blur"] = "20" }
M.ghostty_opaque = { ["background-opacity"] = "1", ["background-blur"] = "false" }

function M.sync_ghostty_transparency(on)
	ghostty_set(on and M.ghostty_transparent or M.ghostty_opaque)
end

--- Push the active colorscheme out to tmux and ghostty.
function M.sync_terminal(name)
	sync_tmux()
	sync_ghostty(name or M.active())
end

---------------------------------------------------------------------------
-- applying / switching
---------------------------------------------------------------------------

--- Switch colorscheme. `persist` defaults to true.
function M.set(name, persist)
	if not vim.tbl_contains(M.themes, name) then
		vim.notify("unknown theme: " .. tostring(name), vim.log.levels.WARN)
		return false
	end
	-- Most schemes pick their variant from 'background', so it has to be set
	-- first: otherwise leaving lauds (which sets it to light) would land on
	-- gruvbox light, rose-pine dawn, and so on.
	vim.o.background = M.mode(name)
	local ok, err = pcall(vim.cmd.colorscheme, name)
	if not ok then
		vim.notify("theme '" .. name .. "' failed: " .. tostring(err), vim.log.levels.ERROR)
		return false
	end
	-- persist == false is the startup apply: don't rewrite the ghostty config
	-- and signal it on every nvim launch, only on a deliberate switch.
	if persist ~= false then
		remember(name)
		M.sync_terminal(name)
	end
	return true
end

--- Flip between the last dark and the last light scheme.
function M.toggle()
	local other = M.mode(M.active()) == "light" and "dark" or "light"
	return M.set(M.last(other))
end

--- Telescope picker with live preview: the scheme is applied as you move
--- through the list and put back if you dismiss it.
---
--- Not vim.ui.select: that one is neovim's builtin, which draws the list with
--- |inputlist()|, and noice routes those messages to the "mini" view, so only
--- the prompt is visible. Telescope is already a dependency, so this avoids
--- adding telescope-ui-select just for one command.
function M.pick()
	local ok, pickers = pcall(require, "telescope.pickers")
	if not ok then
		vim.ui.select(M.ordered(), { prompt = "Colorscheme" }, function(choice)
			if choice then
				M.set(choice)
			end
		end)
		return
	end

	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")
	local dropdown = require("telescope.themes").get_dropdown({ previewer = false })

	local previous = M.active()
	local restore = true

	local picker = pickers.new(dropdown, {
		prompt_title = "Colorscheme",
		finder = finders.new_table({
			results = M.ordered(),
			entry_maker = function(name)
				local display = M.mode(name) == "light" and name .. "  (light)" or name
				return { value = name, display = display, ordinal = display }
			end,
		}),
		sorter = conf.generic_sorter({}),
		attach_mappings = function(prompt_bufnr)
			actions.select_default:replace(function()
				local selection = action_state.get_selected_entry()
				if not selection then
					return
				end
				restore = false
				actions.close(prompt_bufnr)
				M.set(selection.value) -- persists and syncs tmux + ghostty
			end)
			return true
		end,
	})

	-- Preview on every selection change, keyboard or mouse. persist = false, so
	-- nothing is written to disk and the terminal isn't signalled while browsing.
	local set_selection = picker.set_selection
	picker.set_selection = function(self, row)
		set_selection(self, row)
		local selection = action_state.get_selected_entry()
		if selection then
			M.set(selection.value, false)
		end
	end

	-- Dismissed with <Esc>: put back what was there before.
	local close_windows = picker.close_windows
	picker.close_windows = function(status)
		close_windows(status)
		if restore and M.active() ~= previous then
			M.set(previous, false)
		end
	end

	picker:find()
end

function M.setup()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("j_theme", { clear = true }),
		callback = function()
			cache = nil
			if M.transparent() then
				clear_backgrounds()
			end
		end,
	})

	if not M.set(M.current(), false) then
		M.set(M.default, false)
	end
	-- Seed the per-mode memory from the scheme you were already on, so the
	-- first toggle back lands there rather than on the default.
	local mode = M.mode(M.active())
	if vim.fn.filereadable(mode_file[mode]) == 0 then
		write_theme(mode_file[mode], M.active())
	end

	vim.api.nvim_create_user_command("Theme", function(opts)
		if opts.args == "" then
			M.pick()
		else
			M.set(opts.args)
		end
	end, {
		nargs = "?",
		complete = function(lead)
			return vim.tbl_filter(function(t)
				return t:find(lead, 1, true) == 1
			end, M.ordered())
		end,
		desc = "Switch colorscheme (remembered across restarts)",
	})

	vim.api.nvim_create_user_command("ThemeToggle", M.toggle, {
		desc = "Switch between your last dark and last light colorscheme",
	})

	vim.api.nvim_create_user_command("ThemeTransparent", function()
		M.set_transparent()
	end, { desc = "Toggle a transparent background (remembered across restarts)" })

	vim.api.nvim_create_user_command("ThemeSync", function()
		M.sync_terminal()
	end, { desc = "Re-push the active colorscheme to tmux and ghostty" })

	vim.keymap.set("n", "<leader>uc", M.pick, { desc = "Pick colorscheme" })
	vim.keymap.set("n", "<leader>ut", M.toggle, { desc = "Toggle dark/light colorscheme" })
	vim.keymap.set("n", "<leader>ub", function()
		M.set_transparent()
	end, { desc = "Toggle transparent background" })
end

return M
