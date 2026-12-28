vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

for _, mod in ipairs({ "core", "ui", "workflow", "edit" }) do
	require("plugins.mini." .. mod)
end
