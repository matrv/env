local plugins = {
	"gitsigns",
	"snacks",
	"catppuccin",
	"mini",
	"nvim-lspconfig",
	"conform",
	"blink",
	"tiny-cmdline",
	"treesitter",
	"undotree",
	"grug-far",
}

for _, plugin in ipairs(plugins) do
	require("plugins." .. plugin)
end
