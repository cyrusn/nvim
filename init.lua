vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

for _, pattern in ipairs({ "lua/config/*.lua", "lua/plugins/*.lua", "lua/plugins/*/init.lua" }) do
	for _, file in ipairs(vim.api.nvim_get_runtime_file(pattern, true)) do
		local name = file:match("/lua/(.+)%.lua$"):gsub("/", "."):gsub("%.init$", "")
		require(name)
	end
end
