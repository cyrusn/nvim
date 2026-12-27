local mini = require("plugins.mini")
local palette = mini.palette
local prompt = mini.prompt
local cmd = mini.cmd

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

palette({
	ts = {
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
