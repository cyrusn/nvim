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

require("mini.git").setup()
require("mini.diff").setup(mini_diff_opts)

local MiniExtra = require("mini.extra")
local mini = require("plugins.mini")
local scoped = require("plugins.mini.pick").scoped

scoped("git_branches", MiniExtra.pickers.git_branches, { "local", "remotes" })
scoped("git_files", MiniExtra.pickers.git_files, { "modified", "staged", "ignored", "untracked" })
scoped("git_hunks", MiniExtra.pickers.git_hunks, { "unstaged", "staged" })

local function toggle_hunk_overlay()
	require("mini.diff").toggle_overlay()
end

local actions = {
	stage_buffer = "<cmd>Git add %<cr>",
	reset_buffer = "<cmd>Git restore --worktree -- %<cr>",
	unstage_buffer = "<cmd>Git restore --staged -- %<cr>",
	toggle_hunk_overlay = toggle_hunk_overlay,
	diff_buffer = "<cmd>Git diff -- %<cr>",
	diff_staged_buffer = "<cmd>Git diff --cached -- %<cr>",
	blame_buffer = "<cmd>vertical Git blame -- %<cr>",
}

mini.group("git_actions", actions)

vim.keymap.set("n", "<leader>gs", function()
	return require("mini.diff").operator("apply") .. "ih"
end, { expr = true, desc = "Stage Hunk" })
vim.keymap.set("n", "<leader>gr", function()
	return require("mini.diff").operator("reset") .. "ih"
end, { expr = true, desc = "Reset Hunk" })

vim.keymap.set({ "n", "x" }, "<leader>ga", "<cmd>Pick git_actions<cr>", { desc = "Git Actions" })
