local mini = require("plugins.mini")
local palette = mini.palette
local cmd = mini.cmd
local prompt = mini.prompt

vim.pack.add({
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/neovim/nvim-lspconfig",
})

require("mason").setup()
require("mason-lspconfig").setup()

palette({
	mason = {
		open = cmd("Mason"),
		update = cmd("MasonUpdate"),
		install = prompt("MasonInstall"),
		uninstall = prompt("MasonUninstall"),
	},
})
