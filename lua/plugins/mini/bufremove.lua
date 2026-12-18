require("mini.bufremove").setup()

local bufremove = require("mini.bufremove")

local function delete_other_buffers(force)
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.bo[buf].buflisted then
			bufremove.delete(buf, force or false)
		end
	end
end

require("plugins.mini").flatten("bufremove", {
	delete = function() bufremove.delete(0, false) end,
	delete_others = function() delete_other_buffers(false) end,
})
