return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"rcarriga/nvim-dap-ui",
		"nvim-neotest/nvim-nio",
	},
	config = function()
		local dap, dapui = require("dap"), require("dapui")
		dapui.setup()
		dap.listeners.after.event_initialized["dapui"] = function()
			dapui.open()
		end
		dap.listeners.before.event_terminated["dapui"] = function()
			dapui.close()
		end
		dap.listeners.before.event_exited["dapui"] = function()
			dapui.close()
		end

		vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
		vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Debug: start/continue" })
		vim.keymap.set("n", "<leader>do", dap.step_over, { desc = "Debug: step over" })
		vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "Debug: step into" })
		vim.keymap.set("n", "<leader>dO", dap.step_out, { desc = "Debug: step out" })
		vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Debug: toggle UI" })
	end,
}
