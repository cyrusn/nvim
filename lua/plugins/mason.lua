local palette = require("palette")
local cmd = palette.cmd
local prompt = palette.prompt

require("mason").setup()
require("mason-lspconfig").setup()

palette.add({
	mason = {
		open = cmd("Mason"),
		update = cmd("MasonUpdate"),
		install = prompt("MasonInstall"),
		uninstall = prompt("MasonUninstall"),
	},
})
