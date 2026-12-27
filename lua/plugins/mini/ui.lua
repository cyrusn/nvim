local mini = require("plugins.mini")
local palette = mini.palette

-- mini.tabline
require("mini.tabline").setup()

-- mini.statusline
local MiniStatusline = require("mini.statusline")

local active_content = function()
	local git_summary = vim.b.minigit_summary

	local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
	local diff = MiniStatusline.section_diff({ trunc_width = 75 })
	local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75 })
	local git = (git_summary and git_summary.head_name) and (" " .. git_summary.head_name) or ""
	local lsp = MiniStatusline.section_lsp({ trunc_width = 75 })
	local filename = vim.bo.buftype == "terminal" and "%t" or "%f %h%m%r"
	local fileinfo = "%y %{toupper(&fenc==''?&enc:&fenc)}"
	local location = "%l/%3L (%p%%) Col:%2c"
	local search = MiniStatusline.section_searchcount({ trunc_width = 75 })

	return MiniStatusline.combine_groups({

		{ hl = mode_hl, strings = { mode } },
		{ hl = "MiniStatuslineDevinfo", strings = { git } },
		"%<", -- Mark general truncate point
		{ hl = "MiniStatuslineFilename", strings = { filename } },
		"%=", -- End left alignment
		{ hl = "MiniStatuslineFilename", strings = { diff, diagnostics, lsp } },
		{ hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
		{ hl = mode_hl, strings = { search, location } },
	})
end

MiniStatusline.setup({
	content = {
		active = active_content,
		inactive = nil,
	},
	use_icons = true,
})

-- mini.statuscolumn
local MiniStatuscolumn = require("mini.statuscolumn")
MiniStatuscolumn.setup({
	content = MiniStatuscolumn.gen_content.main({
		{ sep = "   " },
	}),
})

-- mini.indentscope
local MiniIndentscope = require("mini.indentscope")
MiniIndentscope.setup({
	symbol = "│",
	draw = {
		delay = 0,
		animation = MiniIndentscope.gen_animation.none(),
	},
})

local indentscope_group = vim.api.nvim_create_augroup("MiniIndentscopeDisable", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	group = indentscope_group,
	pattern = { "checkhealth", "git", "help", "mason", "minifiles", "mininotify", "minipick", "qf" },
	callback = function(ev)
		vim.b[ev.buf].miniindentscope_disable = true
	end,
})
vim.api.nvim_create_autocmd("TermOpen", {
	group = indentscope_group,
	callback = function(ev)
		vim.b[ev.buf].miniindentscope_disable = true
	end,
})

-- mini.hipatterns
local MiniHipatterns = require("mini.hipatterns")
local hi_words = require("mini.extra").gen_highlighter.words
MiniHipatterns.setup({
	highlighters = {
		fixme = hi_words({ "FIXME" }, "MiniHipatternsFixme"),
		hack = hi_words({ "HACK" }, "MiniHipatternsHack"),
		todo = hi_words({ "TODO" }, "MiniHipatternsTodo"),
		note = hi_words({ "NOTE" }, "MiniHipatternsNote"),
		hex_color = MiniHipatterns.gen_highlighter.hex_color(),
	},
})

-- mini.notify
local MiniNotify = require("mini.notify")
local MiniPick = require("mini.pick")

local function clean_msg(msg)
	return (msg:gsub("\n", " "))
end

local function format_notify_line(notif)
	return string.format("[%s] %s", os.date("%H:%M", notif.ts_update), clean_msg(notif.msg))
end

MiniNotify.setup({
	content = { format = format_notify_line },
	window = { config = { border = "none" } },
})

local notify_history = function()
	local history = MiniNotify.get_all()
	table.sort(history, function(a, b)
		return a.ts_update > b.ts_update
	end)

	local items = vim.tbl_map(function(notif)
		return { text = format_notify_line(notif), msg = clean_msg(notif.msg) }
	end, history)

	MiniPick.start({
		source = {
			name = "Notification history",
			items = items,
			choose = function(item)
				vim.fn.setreg("+", item.msg)
			end,
		},
	})
end

palette({
	notify = {
		history = notify_history,
	},
})

-- mini.cmdline
require("mini.cmdline").setup()

-- mini.input
require("mini.input").setup()

-- mini.clue
local MiniClue = require("mini.clue")
MiniClue.setup({
	triggers = {
		{ mode = { "n", "x" }, keys = "<leader>" },
		{ mode = { "n", "x" }, keys = [[\]] },
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },
		{ mode = "i", keys = "<C-x>" },
		{ mode = { "n", "x" }, keys = "g" },
		{ mode = { "n", "x" }, keys = "s" },
		{ mode = { "n", "x" }, keys = "'" },
		{ mode = { "n", "x" }, keys = "`" },
		{ mode = { "n", "x" }, keys = '"' },
		{ mode = { "i", "c" }, keys = "<C-r>" },
		{ mode = "n", keys = "<C-w>" },
		{ mode = { "n", "x" }, keys = "z" },
	},
	clues = {
		MiniClue.gen_clues.square_brackets(),
		MiniClue.gen_clues.builtin_completion(),
		{
			{ mode = { "n", "x" }, keys = "gr", desc = "+LSP" },
			{ mode = { "n", "x" }, keys = "g'", desc = "+Jump to mark (line)" },
			{ mode = { "n", "x" }, keys = "g`", desc = "+Jump to mark (exact)" },
		},
		MiniClue.gen_clues.g(),
		MiniClue.gen_clues.marks(),
		MiniClue.gen_clues.registers(),
		MiniClue.gen_clues.windows({
			submode_move = true,
			submode_navigate = true,
			submode_resize = true,
		}),
		MiniClue.gen_clues.z(),
	},
	window = {
		delay = 200,
	},
})
