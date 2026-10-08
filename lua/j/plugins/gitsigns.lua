-- Git hunk signs in the gutter, plus current-line blame.
--
-- The gutter is one cell wide (`signcolumn = "yes"` in init.lua) and git owns
-- it: diagnostics deliberately run with `signs = false` (see lsp-zero.lua) so
-- the two never fight over the same cell.
--
-- lualine's diff component reads the counts this plugin publishes on
-- `b:gitsigns_status_dict` -- see the `source` function in lualine.lua.
return {
	"lewis6991/gitsigns.nvim",
	-- Not VeryLazy: nothing here is useful until a real file is open, so
	-- launching into the Alpha dashboard never pays for it.
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		require("gitsigns").setup({
			-- Thin bars rather than the usual +/~/-: they read as a continuous
			-- edge down the gutter instead of competing with the line numbers.
			signs = {
				add = { text = "┃" },
				change = { text = "┃" },
				delete = { text = "▁" },
				topdelete = { text = "▔" },
				changedelete = { text = "~" },
				untracked = { text = "┆" },
			},

			-- Staged signs default to ON, which means two diffs per buffer and a
			-- second glyph competing for the one cell we have. Off.
			signs_staged_enable = false,

			-- One sign per line is the whole vocabulary; no number or line
			-- highlights, and no word diff (it re-highlights on every update).
			numhl = false,
			linehl = false,
			word_diff = false,

			-- Keeps signs honest across external git operations (checkout,
			-- rebase, commit from another pane). A libuv fs watcher, not a poll.
			watch_gitdir = { follow_files = true },

			-- Untracked files have no hunks worth computing -- the whole file is
			-- "new", so the gutter would just be one long bar.
			attach_to_untracked = false,

			current_line_blame = true,
			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol",
				-- 500 instead of the 1000 default: still one async `git blame`
				-- per line you settle on, but it feels attached to the cursor.
				delay = 500,
				-- The reason blame is affordable: unfocused windows don't blame,
				-- so a split or a background nvim costs nothing.
				use_focus = true,
				ignore_whitespace = false,
			},
			current_line_blame_formatter = "   <author>, <author_time:%R> · <summary>",

			-- Match init.lua's `updatetime = 200` so signs and CursorHold work
			-- settle together instead of on two different clocks.
			update_debounce = 200,

			-- Machine-generated files, lock files and vendored bundles aren't
			-- worth a diff; 40000 (the default) is high enough to still hurt.
			max_file_length = 20000,
		})
	end,
}
