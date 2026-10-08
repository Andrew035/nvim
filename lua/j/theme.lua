-- Single source of truth for colorschemes.
--
--   * M.themes            every scheme you can switch to (name = :colorscheme name)
--   * :Theme [name]       switch instantly; remembered across restarts
--   * lualine reads its palette from here, so there is nothing to keep in sync
--
-- Adding a scheme = one line in lua/j/plugins/colorscheme.lua + one line in M.themes.

local M = {}

local state_file = vim.fn.stdpath("state") .. "/colorscheme.txt"

M.default = "kanagawa"

-- Order here is the order in the picker.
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
	"night-owl",
	"vscode",
}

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
	-- Defines neither Function nor Diagnostic*, so neovim's stock cyan and
	-- pink leak through; LineNr is a flat #444444.
	["night-owl"] = { green = "#addb67", blue = "#82aaff", purple = "#c792ea", red = "#ef5350", border = "#5f7e97" },
	-- String is orange and Function yellow; use the familiar VS Code
	-- teal/blue/magenta instead.
	vscode = { green = "#4ec9b0", blue = "#569cd6", purple = "#c586c0", red = "#f44747" },
}

-- Cleared after every colorscheme change so transparency does not depend on
-- each plugin shipping a `transparent` option.
M.transparent_groups = {
	"Normal",
	"NormalNC",
	"NormalFloat",
	"FloatBorder",
	"FloatTitle",
	"SignColumn",
	"FoldColumn",
	"LineNr",
	"CursorLineNr",
	"StatusLine",
	"StatusLineNC",
	"TabLine",
	"TabLineFill",
	"TabLineSel",
	"WinBar",
	"WinBarNC",
	"Pmenu",
	"PmenuSbar",
	"TelescopeNormal",
	"TelescopeBorder",
	"TelescopePromptNormal",
	"TelescopePromptBorder",
	"TelescopeResultsNormal",
	"TelescopeResultsBorder",
	"TelescopePreviewNormal",
	"TelescopePreviewBorder",
	"WhichKeyFloat",
	"WhichKeyNormal",
	"GitSignsAdd",
	"GitSignsChange",
	"GitSignsDelete",
	"GitSignsTopdelete",
	"GitSignsChangedelete",
	"GitSignsUntracked",
	"GitSignsCurrentLineBlame",
	"DiagnosticVirtualTextError",
	"DiagnosticVirtualTextWarn",
	"DiagnosticVirtualTextInfo",
	"DiagnosticVirtualTextHint",
	"NvimTreeNormal",
	"NvimTreeNormalNC",
}

---------------------------------------------------------------------------
-- persistence
---------------------------------------------------------------------------

function M.current()
	local f = io.open(state_file, "r")
	if f then
		local name = vim.trim(f:read("*l") or "")
		f:close()
		if vim.tbl_contains(M.themes, name) then
			return name
		end
	end
	return M.default
end

local function remember(name)
	local f = io.open(state_file, "w")
	if f then
		f:write(name)
		f:close()
	end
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
	["night-owl"] = "Night Owl",
	vscode = "Dark Modern",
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
			.. ',bg=default]#{window_index}:#{window_name}#{window_flags} "',
		'set -g window-status-current-format "#[fg='
			.. c.blue
			.. ',bg=default,bold]#{window_index}:#{window_name}#{window_flags} "',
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

local function sync_ghostty(name)
	local want = M.ghostty[name]
	if not want or vim.fn.filereadable(ghostty_conf) == 0 then
		return
	end

	local lines = vim.fn.readfile(ghostty_conf)
	local replaced = false
	for i, line in ipairs(lines) do
		-- only the active (uncommented) theme line
		if line:match("^%s*theme%s*=") then
			lines[i] = "theme = " .. want
			replaced = true
			break
		end
	end
	if not replaced then
		table.insert(lines, "theme = " .. want)
	end
	vim.fn.writefile(lines, ghostty_conf)

	-- Ghostty reloads its config on SIGUSR2 and re-colors open windows.
	vim.system({ "pkill", "-USR2", "-x", "ghostty" })
end

--- Push the active colorscheme out to tmux and ghostty.
function M.sync_terminal(name)
	sync_tmux()
	sync_ghostty(name or M.active())
end

---------------------------------------------------------------------------
-- applying / switching
---------------------------------------------------------------------------

local function clear_backgrounds()
	-- Some schemes (night-owl) paint their editor background onto stray groups
	-- like EndOfBuffer, Folded or shComment. Anything matching Normal's bg is
	-- meant to look like the editor, so it goes transparent too.
	local editor_bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg

	local function clear(group, hl)
		hl.bg, hl.ctermbg = nil, nil
		pcall(vim.api.nvim_set_hl, 0, group, hl)
	end

	for _, group in ipairs(M.transparent_groups) do
		local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
		if ok and hl and next(hl) ~= nil and hl.bg ~= nil then
			clear(group, hl)
		end
	end

	if editor_bg then
		for group, hl in pairs(vim.api.nvim_get_hl(0, {})) do
			if not hl.link and hl.bg == editor_bg then
				clear(group, hl)
			end
		end
	end
end

--- Switch colorscheme. `persist` defaults to true.
function M.set(name, persist)
	if not vim.tbl_contains(M.themes, name) then
		vim.notify("unknown theme: " .. tostring(name), vim.log.levels.WARN)
		return false
	end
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
		vim.ui.select(M.themes, { prompt = "Colorscheme" }, function(choice)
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
		finder = finders.new_table({ results = M.themes }),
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
			clear_backgrounds()
		end,
	})

	if not M.set(M.current(), false) then
		M.set(M.default, false)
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
			end, M.themes)
		end,
		desc = "Switch colorscheme (remembered across restarts)",
	})

	vim.api.nvim_create_user_command("ThemeSync", function()
		M.sync_terminal()
	end, { desc = "Re-push the active colorscheme to tmux and ghostty" })

	vim.keymap.set("n", "<leader>uc", M.pick, { desc = "Pick colorscheme" })
end

return M
