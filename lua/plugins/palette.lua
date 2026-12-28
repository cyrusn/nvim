local palette = require("palette")
local cmd = palette.cmd

palette.add({
	health = cmd("checkhealth"),
	restart = cmd("restart"),
	update = vim.pack.update,
	format = cmd("lua vim.lsp.buf.format({ async = true })"),
	buf = {
		write = cmd("w"),
		write_all = cmd("wa"),
	},
	git = {
		lazygit = cmd("terminal lazygit"),
	},
})

vim.keymap.set({ "n", "x" }, "<leader>p", palette.open, { desc = "Command Palette" })
