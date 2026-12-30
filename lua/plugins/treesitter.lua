local palette = require("palette")
local prompt = palette.prompt
local cmd = palette.cmd

palette.add({
	treesitter = {
		install = prompt("TSInstall"),
		uninstall = prompt("TSUninstall"),
		update = cmd("TSUpdate"),
	},
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
	callback = function(ev)
		if pcall(vim.treesitter.start, ev.buf) and ev.match ~= "diff" and ev.match ~= "git" then
			vim.wo[0][0].foldmethod = "expr"
			vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
		end
	end,
})
