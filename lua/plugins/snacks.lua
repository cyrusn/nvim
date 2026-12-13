vim.pack.add({ "https://github.com/folke/snacks.nvim" })
require("snacks").setup({
	bigfile = { enabled = true },
	bufdelete = { enabled = true },
	indent = { enabled = true },
	lazygit = { enabled = true },
	notifier = {
		enabled = true,
		style = "minimal",
		width = { min = 40, max = 0.4 },
		height = { min = 1, max = 0.6 },
		top_down = false,
		margin = {
			top = 0,
			right = 0,
			bottom = 1,
		},
	},
	quickfile = { enabled = true },
	statuscolumn = { enabled = true },
	terminal = { enabled = true },
	toggle = { enabled = true },
})

vim.keymap.set("n", "<leader>gg", "<cmd>lua Snacks.lazygit()<cr>", { desc = "Lazygit" })
vim.keymap.set("n", "<leader>cn", "<cmd>lua Snacks.rename.rename_file()<cr>", { desc = "Rename File" })
vim.keymap.set("n", "<leader>b.", "<cmd>lua Snacks.scratch()<cr>", { desc = "Toggle Scratch Buffer" })
vim.keymap.set("n", "<leader>bs", "<cmd>lua Snacks.scratch.select()<cr>", { desc = "Select Scratch Buffer" })
vim.keymap.set("n", "<leader>bd", "<cmd>lua Snacks.bufdelete.delete()<cr>", { desc = "Delete Buffer" })
vim.keymap.set("n", "<leader>bo", "<cmd>lua Snacks.bufdelete.other()<cr>", { desc = "Delete other buffers" })
vim.keymap.set("n", "<leader>ut", "<cmd>lua Snacks.terminal()<cr>", { desc = "Terminal" })

vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("cyrusn_snacks_toggle", { clear = true }),
	callback = function()
		local toggle = require("snacks.toggle")
		toggle.option("spell", { name = "Spelling" }):map("<leader>us")
		toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
		toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
		toggle.diagnostics():map("<leader>ud")
		toggle.line_number():map("<leader>ul")
		toggle.treesitter():map("<leader>uT")
		toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
		toggle.inlay_hints():map("<leader>uh")
		toggle.indent():map("<leader>ug")
		toggle.dim():map("<leader>uD")
		toggle.zen():map("<leader>uz")
		toggle.words():map("<leader>uW")
		toggle.scroll():map("<leader>uS")
		toggle
			.option(
				"conceallevel",
				{ off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Conceal Level" }
			)
			:map("<leader>uc")
	end,
})
