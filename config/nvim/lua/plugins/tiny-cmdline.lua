vim.o.cmdheight = 0
require("vim._core.ui2").enable({})

require("config.pack").add("rachartier/tiny-cmdline.nvim")

local cmdline = require("tiny-cmdline")
cmdline.setup({
	width = { value = 60 },
	position = { x = "50%", y = "10%" },
	on_reposition = cmdline.adapters.blink,
})
