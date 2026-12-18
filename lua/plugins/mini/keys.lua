require("plugins.mini").flatten("code", {
	code_action = vim.lsp.buf.code_action,
	incoming_calls = vim.lsp.buf.incoming_calls,
	outgoing_calls = vim.lsp.buf.outgoing_calls,
})
