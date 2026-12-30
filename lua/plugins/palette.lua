local palette = require("palette")
local cmd = palette.cmd
local func = palette.func

palette.add({
	restart = cmd("restart"),
	pack = {
		update = vim.pack.update,
		delete = cmd("packdel ++all"),
	},
	buf = {
		write = cmd("w"),
		write_all = cmd("wa"),
	},
	git = {
		lazygit = cmd("terminal lazygit"),
		commit = func(vim.ui.input, {
			prompt = "Commit message: ",
		}, function(msg)
			if msg and msg ~= "" then
				vim.cmd("Git commit -m " .. vim.fn.fnameescape(msg))
			end
		end),
	},
	sys = {
		format = cmd("lua vim.lsp.buf.format({ async = true })"),
		health = cmd("checkhealth"),
		open_folder = cmd("Open ."),
		open_link = cmd('lua vim.ui.open(vim.fn.expand("<cfile>"))'),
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
