return {
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		cmd = { "ToggleTerm", "TermExec" },
		keys = {
			{ "<C-\\>", "<cmd>ToggleTerm direction=float<CR>", desc = "Toggle terminal" },
			{ "<leader>tf", "<cmd>ToggleTerm direction=float<CR>", desc = "Float terminal" },
			{ "<leader>th", "<cmd>ToggleTerm direction=horizontal<CR>", desc = "Horizontal terminal" },
			{ "<leader>tv", "<cmd>ToggleTerm direction=vertical<CR>", desc = "Vertical terminal" },
			{
				"<leader>gg",
				function()
					require("toggleterm.terminal").Terminal
						:new({ cmd = "lazygit", direction = "float", hidden = true })
						:toggle()
				end,
				desc = "Lazygit",
			},
		},
		opts = {
			size = function(term)
				if term.direction == "horizontal" then
					return 14
				end
				if term.direction == "vertical" then
					return vim.o.columns * 0.4
				end
			end,
			open_mapping = nil, -- we define our own keys above
			shade_terminals = false,
			float_opts = { border = "rounded" },
		},
	},
}
