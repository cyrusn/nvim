vim.api.nvim_create_autocmd("BufReadPost", {
	group = vim.api.nvim_create_augroup("cyrusn_last_loc", { clear = true }),
	callback = function(event)
		local exclude = { "gitcommit" }
		local buf = event.buf
		if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].cyrusn_last_loc then
			return
		end
		vim.b[buf].cyrusn_last_loc = true
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		local lcount = vim.api.nvim_buf_line_count(buf)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("cyrusn_prose_settings", { clear = true }),
	pattern = { "gitcommit", "markdown", "text" },
	callback = function(ev)
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
		if ev.match ~= "text" then
			vim.opt_local.conceallevel = 1
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("cyrusn_help_settings", { clear = true }),
	pattern = "help",
	command = "wincmd L",
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("cyrusn_git_folding", { clear = true }),
	pattern = { "git", "diff" },
	callback = function()
		vim.opt_local.foldmethod = "expr"
		vim.opt_local.foldexpr = "v:lua.MiniGit.diff_foldexpr()"
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("cyrusn_close_with_q", { clear = true }),
	pattern = { "checkhealth", "git", "help", "man", "qf" },
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close window" })
	end,
})

vim.api.nvim_create_autocmd("VimResized", {
	group = vim.api.nvim_create_augroup("cyrusn_resize_splits", { clear = true }),
	command = "tabdo wincmd =",
})

vim.api.nvim_create_autocmd("BufWritePre", {
	group = vim.api.nvim_create_augroup("cyrusn_auto_create_dir", { clear = true }),
	callback = function(ev)
		if ev.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = vim.uv.fs_realpath(ev.match) or ev.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})
