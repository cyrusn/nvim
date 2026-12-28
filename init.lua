vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

for _, file in ipairs(vim.api.nvim_get_runtime_file("lua/config/*.lua", true)) do
	require("config." .. vim.fn.fnamemodify(file, ":t:r"))
end

require("plugins")
