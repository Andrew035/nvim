return {
	"windwp/nvim-autopairs",
	event = "InsertEnter",
	config = function()
		require("nvim-treesitter").setup({
			check_ts = true,
		})
	end,
	-- use opts = {} for passing setup options
	-- this is equalent to setup({}) function
}
