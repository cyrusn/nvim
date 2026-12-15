local submodules = {
	"mini",
}

for _, dir in ipairs(submodules) do
	local files = vim.api.nvim_get_runtime_file("lua/plugins/" .. dir .. "/*.lua", true)
	local has_core = false
	local name = "_index"

	for _, file in ipairs(files) do
		if vim.fn.fnamemodify(file, ":t") == name .. ".lua" then
			has_core = true
			break
		end
	end

	if has_core then
		require("plugins." .. dir .. "." .. name)
	end

	for _, file in ipairs(files) do
		local name = vim.fn.fnamemodify(file, ":t:r")
		if name ~= "_index" then
			require("plugins." .. dir .. "." .. name)
		end
	end
end
