local mini = require("plugins.mini")

-- mini.basics
require("mini.basics").setup({
	options = {
		basic = true,
		extra_ui = false,
		win_borders = "default",
	},
	mappings = {
		basic = true,
		option_toggle_prefix = "<leader>u",
		windows = true,
		move_with_alt = true,
	},
	autocommands = {
		basic = true,
		relnum_in_visual_mode = false,
	},
})
mini.flatten({
	basic = { write_all = "<cmd>wa<cr>" },
})

-- mini.bufremove
local bufremove = require("mini.bufremove")
bufremove.setup()

local function delete_other_buffers()
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.bo[buf].buflisted then
			bufremove.delete(buf, false)
		end
	end
end

mini.flatten({
	buf = {
		delete = "<cmd>lua MiniBufremove.delete(0, false)<cr>",
		delete_others = delete_other_buffers,
	},
})

-- mini.diff and mini.git
local mini_diff_opts = {
	view = {
		style = "sign",
		signs = { add = "+", change = "~", delete = "-" },
	},
	mappings = {
		apply = "<leader>gs",
		reset = "<leader>gr",
		textobject = "ih",
		goto_prev = "[h",
		goto_next = "]h",
		goto_first = "[H",
		goto_last = "]H",
	},
}

local MiniDiff = require("mini.diff")
require("mini.git").setup()
MiniDiff.setup(mini_diff_opts)

vim.keymap.set("n", "<leader>gs", function()
	return MiniDiff.operator("apply") .. "ih"
end, { expr = true, desc = "Stage Hunk" })
vim.keymap.set("n", "<leader>gr", function()
	return MiniDiff.operator("reset") .. "ih"
end, { expr = true, desc = "Reset Hunk" })

mini.flatten({
	git = {
		stage_buffer = "<cmd>Git add %<cr>",
		reset_buffer = "<cmd>Git restore --worktree -- %<cr>",
		unstage_buffer = "<cmd>Git restore --staged -- %<cr>",
		toggle_hunk_overlay = MiniDiff.toggle_overlay,
		diff_buffer = "<cmd>Git diff -- %<cr>",
		diff_staged_buffer = "<cmd>Git diff --cached -- %<cr>",
		blame_buffer = "<cmd>vertical Git blame -- %<cr>",
	},
})

-- mini.extra
require("mini.extra").setup()
mini.flatten({
	history = { "cmd", "search" },
	list = { "quickfix", "location", "jump", "change" },
	buf_lines = { "current" },
}, { exclude = { "list", "history" } })

-- mini.files
local MiniFiles = require("mini.files")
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
})
local minifiles_toggle = function(...)
	if MiniFiles.close() == nil then
		MiniFiles.open(...)
	end
end

vim.keymap.set("n", "<leader>e", function()
	minifiles_toggle(vim.api.nvim_buf_get_name(0))
end, { desc = "Explorer" })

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
vim.keymap.set({ "n", "v" }, "<leader>p", "<cmd>Pick registry<cr>", { desc = "Pickers" })
vim.keymap.set("n", "<leader><tab>", MiniPick.builtin.resume, { desc = "Pickers Resume" })
vim.keymap.set("n", "<leader><space>", MiniPick.builtin.files, { desc = "Find Files" })

mini.flatten({
	grep = {
		word = function(local_opts)
			return MiniPick.builtin.grep(
				vim.tbl_extend("force", { pattern = vim.fn.expand("<cword>") }, local_opts or {})
			)
		end,
	},
}, { exclude = { "cli" } })

-- mini.sessions
local MiniSessions = require("mini.sessions")
local project_root = function()
	local cwd = assert(vim.uv.cwd())
	return vim.fs.root(0, { ".git" }) or vim.fs.root(cwd, { ".git" }) or cwd
end

local session_name = function()
	local root = project_root()
	local basename = vim.fs.basename(root)
	if basename == "" then
		basename = "root"
	end

	return string.format("%s-%s", basename, vim.fn.sha256(root):sub(1, 12))
end

local load_project_session = function()
	local name = session_name()
	if MiniSessions.detected[name] then
		MiniSessions.read(name)
		return
	end

	vim.notify(string.format("No session found for %s", project_root()), vim.log.levels.INFO)
end

local mini_sessions_opts = {
	directory = vim.fn.stdpath("data") .. "/session",
	autoread = false,
	autowrite = false,
}

MiniSessions.setup(mini_sessions_opts)

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = vim.api.nvim_create_augroup("MiniSessionsAutoSave", { clear = true }),
	callback = function()
		MiniSessions.write(session_name())
	end,
})

mini.flatten({
	session = {
		load = load_project_session,
		select = MiniSessions.select,
		delete = '<cmd>lua MiniSessions.select("delete")<cr>',
		restart = MiniSessions.restart,
	},
})

-- mini.visits
local MiniVisits = require("mini.visits")

MiniVisits.setup()

local sort_latest = MiniVisits.gen_sort.default({ recency_weight = 1 })
local map_iterate_core = function(lhs, direction, desc)
	local opts = { filter = "core", sort = sort_latest, wrap = true }
	local rhs = function()
		MiniVisits.iterate_paths(direction, vim.fn.getcwd(), opts)
	end
	vim.keymap.set("n", lhs, rhs, { desc = desc })
end
map_iterate_core("[v", "forward", "Core label (earlier)")
map_iterate_core("]v", "backward", "Core label (later)")

mini.flatten({
	visit = {
		add = '<cmd>lua MiniVisits.add_label("core")<cr>',
		remove = '<cmd>lua MiniVisits.remove_label("core")<cr>',
		select = '<cmd>lua MiniVisits.select_path(nil, { filter = "core" })<cr>',
	},
})
