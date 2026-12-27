local palette = require("utils.palette")
local cmd = palette.cmd
local func = palette.func

-- mini.pick
local MiniPick = require("mini.pick")
MiniPick.setup({
	mappings = {
		refine = "<C-y>",
		refine_marked = "<C-q>",
	},
})

vim.keymap.set("n", "<leader>,", MiniPick.builtin.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>/", MiniPick.builtin.grep_live, { desc = "Grep" })
vim.keymap.set({ "n", "x" }, "<leader>p", "<cmd>Pick registry<cr>", { desc = "Command Palette" })
vim.keymap.set("n", "<leader><tab>", MiniPick.builtin.resume, { desc = "Resume Palette" })
vim.keymap.set("n", "<leader><space>", MiniPick.builtin.files, { desc = "Find Files" })

local function grep_word(local_opts)
	return MiniPick.builtin.grep(vim.tbl_extend("force", { pattern = vim.fn.expand("<cword>") }, local_opts or {}))
end

palette.add({
	grep = {
		word = grep_word,
	},
})

-- mini.extra (pickers, LSP & diagnostics)
require("mini.extra").setup()
palette.add({
	history = {
		cmd = cmd('Pick history scope="cmd"'),
		search = cmd('Pick history scope="search"'),
	},
	list = {
		quickfix = cmd('Pick list scope="quickfix"'),
		location = cmd('Pick list scope="location"'),
		jump = cmd('Pick list scope="jump"'),
		change = cmd('Pick list scope="change"'),
	},
	buf_lines = {
		current = cmd('Pick buf_lines scope="current"'),
	},
	lsp = {
		declaration = cmd('Pick lsp scope="declaration"'),
		definition = cmd('Pick lsp scope="definition"'),
		document_symbol = cmd('Pick lsp scope="document_symbol"'),
		implementation = cmd('Pick lsp scope="implementation"'),
		references = cmd('Pick lsp scope="references"'),
		type_definition = cmd('Pick lsp scope="type_definition"'),
		workspace_symbol = cmd('Pick lsp scope="workspace_symbol"'),
		workspace_symbol_live = cmd('Pick lsp scope="workspace_symbol_live"'),
		code_action = vim.lsp.buf.code_action,
		rename = vim.lsp.buf.rename,
		incoming_calls = vim.lsp.buf.incoming_calls,
		outgoing_calls = vim.lsp.buf.outgoing_calls,
	},
	diagnostic = {
		current = cmd('Pick diagnostic scope="current"'),
		float = vim.diagnostic.open_float,
		quickfix = vim.diagnostic.setqflist,
	},
}, { exclude = { "list", "history", "buf_lines", "registry", "cli", "lsp" } })

-- mini.files
local MiniFiles = require("mini.files")
local show_dotfiles = true -- show dotfiles by default
local show_gitignored = false -- hide gitignored entries by default
local show_git = false

-- cache: directory -> set of git-ignored direct child names
local ignored_cache = {}

local function get_ignored(dir)
	if ignored_cache[dir] then
		return ignored_cache[dir]
	end

	local set = {}
	if not vim.fs.root(dir, ".git") then
		ignored_cache[dir] = set
		return set
	end

	local names = {}
	for name in vim.fs.dir(dir) do
		table.insert(names, name)
	end

	if #names > 0 then
		local res = vim.system(
			{ "git", "-C", dir, "check-ignore", "-z", "--stdin" },
			{ stdin = table.concat(names, "\0") .. "\0" }
		):wait()

		if res.code == 0 and res.stdout then
			for name in res.stdout:gmatch("[^%z]+") do
				set[name] = true
			end
		end
	end

	ignored_cache[dir] = set
	return set
end

local filter = function(fs_entry)
	if not show_dotfiles and vim.startswith(fs_entry.name, ".") then
		return false
	end
	if not show_git and fs_entry.name == ".git" then
		return false
	end
	if not show_gitignored and get_ignored(vim.fs.dirname(fs_entry.path))[fs_entry.name] then
		return false
	end
	return true
end

local function refresh()
	MiniFiles.refresh({ content = { filter = filter } })
end

local toggle_dotfiles = function()
	show_dotfiles = not show_dotfiles
	refresh()
end

local toggle_gitignored = function()
	show_gitignored = not show_gitignored
	ignored_cache = {}
	refresh()
end

local toggle_git = function()
	show_git = not show_git
	refresh()
end

local files_group = vim.api.nvim_create_augroup("MiniFilesFilter", { clear = true })

vim.api.nvim_create_autocmd("User", {
	group = files_group,
	pattern = "MiniFilesBufferCreate",
	callback = function(args)
		local buf_id = args.data.buf_id
		vim.keymap.set("n", "g.", toggle_dotfiles, { buffer = buf_id, desc = "Toggle dotfiles", nowait = true })
		vim.keymap.set("n", "gi", toggle_gitignored, { buffer = buf_id, desc = "Toggle gitignored", nowait = true })
		vim.keymap.set("n", "gI", toggle_git, { buffer = buf_id, desc = "Toggle .git", nowait = true })
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = files_group,
	pattern = "MiniFilesExplorerClose",
	callback = function()
		ignored_cache = {}
	end,
})

MiniFiles.setup({
	mappings = {
		go_in = "L",
		go_in_plus = "l",
		go_out = "H",
		go_out_plus = "h",
	},
	windows = {
		preview = true,
		width_focus = 25,
		width_nofocus = 15,
		width_preview = 60,
	},
	content = { filter = filter },
})

local function minifiles_toggle(mode)
	if MiniFiles.close() ~= nil then
		return
	end

	if mode == "cwd" then
		MiniFiles.open(vim.fn.getcwd(), false)
		return
	end

	if mode ~= "current" then
		local latest = MiniFiles.get_latest_path()
		if latest then
			MiniFiles.open(latest, true)
			return
		end
	end

	local buf_name = vim.api.nvim_buf_get_name(0)
	local path = vim.fn.filereadable(buf_name) == 1 and buf_name or vim.fn.getcwd()
	MiniFiles.open(path, false)
	MiniFiles.reveal_cwd()
end

local minifiles_picker = function()
	local items = { "latest", "current", "cwd" }
	MiniPick.start({
		source = {
			name = "MiniFiles Mode",
			items = items,
			choose = function(item)
				if not item then
					return
				end
				vim.schedule(function()
					minifiles_toggle(item)
				end)
			end,
		},
	})
end

palette.add({
	files = {
		mode = minifiles_picker,
	},
})

vim.keymap.set("n", "<leader>e", minifiles_toggle, { desc = "Explorer" })

-- mini.bufremove
local MiniBufremove = require("mini.bufremove")
MiniBufremove.setup()

local function delete_other_buffers()
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.bo[buf].buflisted then
			MiniBufremove.delete(buf, false)
		end
	end
end

palette.add({
	buf = {
		delete = func(MiniBufremove.delete, 0, false),
		delete_others = delete_other_buffers,
	},
})

-- mini.bracketed
require("mini.bracketed").setup({
	indent = { suffix = "" },
	diagnostic = { options = { float = { scope = "cursor", focus = false } } },
})

-- mini.git and mini.diff
local MiniGit = require("mini.git")
local MiniDiff = require("mini.diff")
MiniGit.setup()
MiniDiff.setup({
	view = {
		style = "sign",
		signs = { add = "+", change = "~", delete = "-" },
	},
	options = {
		wrap_goto = true,
	},
})

local function diff_hunks_selection(action)
	return function()
		local range = palette.selection
		if not range then
			local line = vim.fn.line(".")
			range = { line_start = line, line_end = line }
		end
		MiniDiff.do_hunks(0, action, range)
	end
end

palette.add({
	git = {
		stage = cmd("Git add %"),
		stage_selection = diff_hunks_selection("apply"),
		unstage = cmd("Git restore --staged -- %"),
		reset = cmd("Git restore --worktree -- %"),
		reset_selection = diff_hunks_selection("reset"),
		overlay = MiniDiff.toggle_overlay,
		diff = cmd("Git diff -- %"),
		diff_staged = cmd("Git diff --cached -- %"),
		blame = cmd("vertical Git blame -- %"),
		show_cursor = MiniGit.show_at_cursor,
	},
})

-- mini.sessions
local MiniSessions = require("mini.sessions")
local function project_root()
	local cwd = assert(vim.uv.cwd())
	return vim.fs.root(0, { ".git" }) or vim.fs.root(cwd, { ".git" }) or cwd
end

local function session_name()
	local root = project_root()
	local basename = vim.fs.basename(root)
	if basename == "" then
		basename = "root"
	end

	return string.format("%s-%s", basename, vim.fn.sha256(root):sub(1, 12))
end

local function should_save_session()
	local ignored_ft = { gitcommit = true, gitrebase = true }
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if
			vim.bo[buf].buflisted
			and vim.bo[buf].buftype == ""
			and not ignored_ft[vim.bo[buf].filetype]
			and vim.api.nvim_buf_get_name(buf) ~= ""
		then
			return true
		end
	end
	return false
end

local function load_project_session()
	local name = session_name()
	if MiniSessions.detected[name] then
		MiniSessions.read(name)
		return
	end

	vim.notify(string.format("No session found for %s", project_root()), vim.log.levels.INFO)
end

MiniSessions.setup({
	directory = vim.fn.stdpath("data") .. "/session",
	autoread = false,
	autowrite = false,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = vim.api.nvim_create_augroup("MiniSessionsAutoSave", { clear = true }),
	callback = function()
		if should_save_session() then
			MiniSessions.write(session_name(), { verbose = false })
		end
	end,
})

palette.add({
	session = {
		load = load_project_session,
		select = MiniSessions.select,
		delete = func(MiniSessions.select, "delete"),
	},
})

-- mini.visits
local MiniVisits = require("mini.visits")
MiniVisits.setup()

local sort_latest = MiniVisits.gen_sort.default({ recency_weight = 1 })
local function map_iterate_core(lhs, direction, desc)
	local opts = { filter = "core", sort = sort_latest, wrap = true }
	vim.keymap.set("n", lhs, function()
		MiniVisits.iterate_paths(direction, vim.fn.getcwd(), opts)
	end, { desc = desc })
end

map_iterate_core("[[", "forward", "Previous label")
map_iterate_core("]]", "backward", "Next label")

local function clear_labels()
	local default_filter = MiniVisits.gen_filter.default()
	local labels = MiniVisits.list_labels("", "", { filter = default_filter })
	for _, label in ipairs(labels) do
		MiniVisits.remove_label(label, "", "")
	end
end

palette.add({
	visit = {
		add = func(MiniVisits.add_label, "core"),
		remove = func(MiniVisits.remove_label, "core"),
		select = func(MiniVisits.select_path, nil, { filter = "core" }),
		clear = clear_labels,
	},
})
