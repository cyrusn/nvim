local palette = require("utils.palette")
local cmd = palette.cmd
local prompt = palette.prompt

vim.pack.add({
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/neovim/nvim-lspconfig",
})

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
