local MiniExtra = require("mini.extra")
local scoped = require("plugins.mini.pick").scoped

MiniExtra.setup()

scoped("lsp", MiniExtra.pickers.lsp, {
	"declaration",
	"definition",
	"document_symbol",
	"implementation",
	"references",
	"type_definition",
	"workspace_symbol",
	"workspace_symbol_live",
})
scoped("list", MiniExtra.pickers.list, { "quickfix", "location", "jump", "change" })
scoped("history", MiniExtra.pickers.history, { cmd = ":", search = "/" })
scoped("buf_lines", MiniExtra.pickers.buf_lines, { "current" })
scoped("diagnostic", MiniExtra.pickers.diagnostic, { "current" })
scoped("keymaps", MiniExtra.pickers.keymaps, { "global", "buf" })
scoped("marks", MiniExtra.pickers.marks, { "global", "buf" })
