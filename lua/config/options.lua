-- General & Timing
vim.opt.autowrite = true
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menuone", "noselect", "fuzzy", "nosort" }
vim.opt.confirm = true
vim.opt.shortmess:append("WcCI")
vim.opt.timeoutlen = 300
vim.opt.undolevels = 10000
vim.opt.undofile = true -- saves undo history across restarts
vim.opt.updatetime = 200

-- Display & UI
vim.o.winborder = "rounded"
vim.opt.laststatus = 3
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 4
vim.opt.list = true
vim.opt.listchars = {
	tab = "│ ",
	lead = "·",
	trail = "·",
	extends = "▸",
	precedes = "◂",
	leadmultispace = "│·",
}

vim.opt.winbar = "%<%f %h%m%r"
vim.opt.statusline = "%<%f %h%m%r %= %y [%{&fenc==''?&enc:&fenc}] [Loc:%l,%c] [%P | %L]"

-- Diagnostics
vim.diagnostic.config({
	severity_sort = true,
	virtual_text = true,
	float = { source = "if_many" },
})

-- Indentation & Folding
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.smartindent = true
vim.opt.tabstop = 2

vim.opt.foldmethod = "indent"
vim.opt.foldlevel = 99

-- Search & Spelling (spell enabled per prose filetype in autocmds.lua)
vim.opt.hlsearch = false
vim.opt.spelllang = { "en" }
vim.opt.spelloptions = "camel"
