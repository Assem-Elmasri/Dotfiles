return {
	{
		"saghen/blink.cmp",
		version = "2", -- use a release tag so the Rust binary downloads prebuilt
		event = "InsertEnter",
		build = function()
			require("blink.cmp").build():pwait()
		end,
		dependencies = {
			"saghen/blink.lib",
			"rafamadriz/friendly-snippets",
			{
				"L3MON4D3/LuaSnip",
				version = "v2.*",
				build = "make install_jsregexp", -- optional, for snippet transforms
				config = function()
					require("luasnip.loaders.from_vscode").lazy_load()
				end,
			},
		},
		opts = {
			keymap = {
				preset = "default",
				-- Ctrl-space: open menu / docs. Ctrl-e: hide.
				-- Ctrl-y: accept. Ctrl-n/p or arrows: navigate.
				-- Tab/Shift-Tab: snippet placeholder jumps.
				["<CR>"] = { "accept", "fallback" },
			},
			appearance = { nerd_font_variant = "mono" },
			completion = {
				documentation = { auto_show = true, auto_show_delay_ms = 200 },
				menu = { border = "rounded" },
				ghost_text = { enabled = true },
			},
			signature = { enabled = true, window = { border = "rounded" } },
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},
			snippets = { preset = "luasnip" },
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
		opts_extend = { "sources.default" },
	},
}
