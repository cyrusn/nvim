-- mini.ai
require("mini.ai").setup()

-- mini.move
require("mini.move").setup()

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
require("mini.completion").setup({
	window = {
		info = { border = "rounded" },
		signature = { border = "rounded" },
	},
})

-- mini.keymap
local map_multistep = require("mini.keymap").map_multistep
map_multistep("i", "<Tab>", { "minisnippets_next", "minisnippets_expand", "pmenu_next" })
map_multistep("i", "<S-Tab>", { "minisnippets_prev", "pmenu_prev" })
map_multistep("i", "<CR>", { "pmenu_accept" })
