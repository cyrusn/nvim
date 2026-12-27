-- mini.ai
require("mini.ai").setup()

-- mini.align
require("mini.align").setup()

-- mini.move
require("mini.move").setup()

-- mini.pairs
require("mini.pairs").setup()

-- mini.splitjoin
require("mini.splitjoin").setup()
for _, mode in ipairs({ "n", "x" }) do
	local map = vim.fn.maparg("gS", mode, false, true)
	if map.rhs then
		vim.keymap.set(mode, "gS", map.rhs, {
			expr = map.expr == 1,
			silent = map.silent == 1,
			desc = "Split/join arguments",
		})
	end
end

-- mini.surround
require("mini.surround").setup()

-- mini.snippets
vim.pack.add({
	"https://github.com/rafamadriz/friendly-snippets",
})

local MiniSnippets = require("mini.snippets")
MiniSnippets.setup({
	snippets = {
		MiniSnippets.gen_loader.from_lang(),
	},
})
MiniSnippets.start_lsp_server({ match = false })

-- mini.completion
local MiniCompletion = require("mini.completion")
MiniCompletion.setup({
	window = {
		info = { border = "rounded" },
		signature = { border = "rounded" },
	},
})
vim.lsp.config("*", { capabilities = MiniCompletion.get_lsp_capabilities() })

-- mini.keymap
local map_multistep = require("mini.keymap").map_multistep
local expand_snippet = {
	condition = function()
		local col = vim.fn.col(".")
		if col <= 1 or not vim.api.nvim_get_current_line():sub(col - 1, col - 1):match("%S") then
			return false
		end
		return #MiniSnippets.expand({ insert = false }) > 0
	end,
	action = function()
		return "<Cmd>lua MiniSnippets.expand()<CR>"
	end,
}

map_multistep("i", "<Tab>", { "minisnippets_next", expand_snippet, "pmenu_next" })
map_multistep("i", "<S-Tab>", { "minisnippets_prev", "pmenu_prev", "decrease_indent" })
map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })
map_multistep("i", "<BS>", { "minipairs_bs" })
