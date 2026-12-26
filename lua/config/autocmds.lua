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

vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		if vim.fn.argc() > 0 then
			vim.cmd("silent! %argdelete")
		end

		vim.schedule(function()
			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if vim.api.nvim_buf_is_valid(buf) then
					local name = vim.api.nvim_buf_get_name(buf)
					if name ~= "" and vim.fn.isdirectory(name) == 1 then
						vim.api.nvim_buf_delete(buf, { force = true })
					end
				end
			end
		end)
	end,
})

vim.api.nvim_create_autocmd("TermClose", {
	group = vim.api.nvim_create_augroup("AutoCloseTerminal", { clear = true }),
	callback = function(args)
		if vim.v.event.status == 0 then
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(args.buf) then
					vim.api.nvim_buf_delete(args.buf, { force = true })
				end
			end)
		end
	end,
})

vim.api.nvim_create_autocmd("TermClose", {
  group = vim.api.nvim_create_augroup("AutoCloseTerminal", { clear = true }),
  callback = function(args)
    if vim.v.event.status == 0 then
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(args.buf) then
          vim.api.nvim_buf_delete(args.buf, { force = true })
        end
      end)
    end
  end,
})
