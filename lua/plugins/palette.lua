local palette = require("palette")
local cmd = palette.cmd

palette.add({
	health = cmd("checkhealth"),
	restart = cmd("restart"),
	pack = {
		update = vim.pack.update,
		delete = cmd("packdel ++all"),
	},
	format = cmd("lua vim.lsp.buf.format({ async = true })"),
	buf = {
		write = cmd("w"),
		write_all = cmd("wa"),
	},
	git = {
		lazygit = cmd("terminal lazygit"),
	},
})

palette.setup({
	sources = {
		function()
			return require("mini.pick").registry
		end,
	},
})
vim.keymap.set({ "n", "x" }, "<leader>p", palette.open, { desc = "Command Palette" })
