-- mini.completion
require("mini.completion").setup({
	window = {
		info = { border = "rounded" },
		signature = { border = "rounded" },
	},
})

-- Picker registry: LSP and diagnostics
require("plugins.mini").flatten({
	lsp = {
		"declaration",
		"definition",
		"document_symbol",
		"implementation",
		"references",
		"type_definition",
		"workspace_symbol",
		"workspace_symbol_live",
	},
	code = {
		code_action = vim.lsp.buf.code_action,
		incoming_calls = vim.lsp.buf.incoming_calls,
		outgoing_calls = vim.lsp.buf.outgoing_calls,
	},
	diagnostic = { "current" },
}, { exclude = { "lsp" } })

-- mini.move
require("mini.move").setup()

-- mini.snippets
vim.pack.add({
	"https://github.com/rafamadriz/friendly-snippets",
})

local snippets = require("mini.snippets")
local gen_loader = snippets.gen_loader

snippets.setup({
	snippets = {
		gen_loader.from_lang(),
	},
})
snippets.start_lsp_server({ match = false })
