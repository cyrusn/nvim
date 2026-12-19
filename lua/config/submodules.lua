local submodules = {
	"mini",
}

for _, dir in ipairs(submodules) do
	local files = vim.api.nvim_get_runtime_file("lua/plugins/" .. dir .. "/*.lua", true)
	local has_init = false

	for _, file in ipairs(files) do
		if vim.fn.fnamemodify(file, ":t") == "init.lua" then
			has_init = true
			break
		end
	end

	if has_init then
		local core = require("plugins." .. dir)
		if type(core) == "table" then
			for _, first in ipairs(core.first or {}) do
				require("plugins." .. dir .. "." .. first)
			end
		end
	end

	for _, file in ipairs(files) do
		local name = vim.fn.fnamemodify(file, ":t:r")
		if name ~= "init" then
			require("plugins." .. dir .. "." .. name)
		end
	end

	require("plugins." .. dir).setup()
end
