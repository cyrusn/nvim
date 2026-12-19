-- mini.clue
local miniclue = require("mini.clue")
local miniclue_opts = {
	triggers = {
		{ mode = { "n", "x" }, keys = "<leader>" },
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },
		{ mode = "i", keys = "<C-x>" },
		{ mode = { "n", "x" }, keys = "g" },
		{ mode = { "n", "x" }, keys = "'" },
		{ mode = { "n", "x" }, keys = "`" },
		{ mode = { "n", "x" }, keys = '"' },
		{ mode = { "i", "c" }, keys = "<C-r>" },
		{ mode = "n", keys = "<C-w>" },
		{ mode = { "n", "x" }, keys = "z" },
	},

	clues = {
		miniclue.gen_clues.square_brackets(),
		miniclue.gen_clues.builtin_completion(),
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows({
			submode_move = true,
			submode_navigate = true,
			submode_resize = true,
		}),
		miniclue.gen_clues.z(),
		{ mode = "n", keys = "<leader>g", desc = "+Git" },
		{ mode = "n", keys = "<leader>u", desc = "+Toggle" },
		{ mode = "n", keys = "<leader>l", desc = "+System" },
		{ mode = "n", keys = "gr", desc = "+LSP" },
	},
	window = {
		delay = 200,
	},
}

miniclue.setup(miniclue_opts)

-- mini.hipatterns
require("mini.hipatterns").setup({
	highlighters = {
		fixme = { pattern = "FIXME", group = "MiniHipatternsFixme" },
		hack = { pattern = "HACK", group = "MiniHipatternsHack" },
		todo = { pattern = "TODO", group = "MiniHipatternsTodo" },
		note = { pattern = "NOTE", group = "MiniHipatternsNote" },
	},
})

-- mini.hues
require("mini.hues").setup({
	background = "#0d1e3a",
	foreground = "#93a1a1",
	n_hues = 8,
	accent = "bg",
	saturation = "medium",
})

-- mini.icons
require("mini.icons").setup()

-- mini.indentscope
local indentscope = require("mini.indentscope")

indentscope.setup({
	symbol = "│",
	draw = {
		delay = 0,
		animation = indentscope.gen_animation.none(),
	},
})

-- mini.input
require("mini.input").setup()

-- mini.notify
require("mini.notify").setup({
	window = {
		config = function()
			local has_statusline = vim.o.laststatus > 0
			local pad = vim.o.cmdheight + (has_statusline and 1 or 0)
			return {
				anchor = "SE",
				border = "none",
				col = vim.o.columns,
				row = vim.o.lines - pad,
			}
		end,
	},
})

-- mini.statuscolumn
local statuscolumn = require("mini.statuscolumn")

statuscolumn.setup({
	content = statuscolumn.gen_content.main({
		{ sep = "  " },
		{ pos = "cursor", sep = "   " },
		{ win = "inactive", sep = "   " },
	}),
})
