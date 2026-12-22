local toggle_quickfix = function()
	local qf_exists = false
	for _, win in pairs(vim.fn.getwininfo()) do
		if win.quickfix == 1 then
			qf_exists = true
			break
		end
	end

	if qf_exists then
		vim.cmd("cclose")
	else
		local qflist = vim.fn.getqflist()
		if #qflist > 0 then
			vim.cmd("copen")
		else
			vim.notify("Quickfix list is empty", vim.log.levels.INFO)
		end
	end
end

local jump_quickfix = function(direction, fallback_cmd)
	return function()
		if _G.MiniBracketed then
			MiniBracketed.quickfix(direction)
		else
			pcall(vim.cmd, fallback_cmd)
		end
	end
end

-- quickfix
vim.keymap.set("n", "<C-n>", jump_quickfix("forward", "cnext"), { desc = "Next Quickfix" })
vim.keymap.set("n", "<C-p>", jump_quickfix("backward", "cprev"), { desc = "Prev Quickfix" })
vim.keymap.set("n", [[\]] .. "q", toggle_quickfix, { desc = "Toggle quickfix window" })

-- buffers
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
