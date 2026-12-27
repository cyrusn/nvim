vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

local M = {}
local modules = { "core", "ui", "workflow", "edit" }

function M.setup()
	for _, mod in ipairs(modules) do
		require("plugins.mini." .. mod)
	end
	require("utils.palette").setup()
end

return M
