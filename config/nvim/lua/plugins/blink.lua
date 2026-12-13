require("config.pack").add("saghen/blink.cmp", {
	version = vim.version.range("1.*"),
})

require("blink.cmp").setup({
	keymap = {
		preset = "default",
		["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
	},
	appearance = {
		nerd_font_variant = "mono",
	},
	completion = {
		documentation = { auto_show = false, auto_show_delay_ms = 500 },
	},
	sources = {
		default = { "lsp", "path", "snippets" },
	},
	fuzzy = { implementation = "lua" },
	signature = { enabled = true },
})
