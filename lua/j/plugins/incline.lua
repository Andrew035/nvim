return {
	"b0o/incline.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = "VeryLazy",
	config = function()
		local devicons = require("nvim-web-devicons")

		require("incline").setup({
			window = {
				margin = { vertical = 0, horizontal = 1 },
				zindex = 10,
			},
			hide = {
				cursorline = "smart",
			},
			render = function(props)
				local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
				local filename = name
				if vim.bo[props.buf].modified then
					filename = "[+] " .. filename
				end

				-- Look up the icon by the real name, not the "[+] " prefixed one.
				local icon, hl = devicons.get_icon(name, vim.fn.fnamemodify(name, ":e"), { default = true })
				return { { icon, group = hl }, { " " }, { filename } }
			end,
		})
	end,
}
