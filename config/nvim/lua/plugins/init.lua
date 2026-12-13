local plugins = {
	"gitsigns",
	"snacks",
	"nui",
	"noice",
	"catppuccin",
	"mini",
	"nvim-lspconfig",
	"conform",
	"blink",
	"treesitter",
	"undotree",
	"grug-far",
}

for _, plugin in ipairs(plugins) do
	require("plugins." .. plugin)
end
