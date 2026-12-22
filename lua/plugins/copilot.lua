vim.pack.add({ "https://github.com/github/copilot.vim" })

vim.g.copilot_no_tab_map = true
vim.keymap.set("i", "<C-y>", function()
	if vim.fn.pumvisible() == 1 then
		return vim.keycode("<C-y>")
	end
	return vim.fn["copilot#Accept"]("")
end, {
	expr = true,
	replace_keycodes = false,
	desc = "Accept completion or Copilot suggestion",
})
