local mini = require("plugins.mini")

-- mini.basics
require("mini.basics").setup({
	options = {
		basic = true,
		extra_ui = true,
		win_borders = "auto",
	},
	mappings = {
		basic = true,
		windows = true,
		move_with_alt = true,
		option_toggle_prefix = [[\]],
		search = true,
	},
	autocommands = {
		basic = true,
		relnum_in_visual_mode = false,
	},
})

-- mini.hues
require("mini.hues").setup({
	background = "#0d1e3a",
	foreground = "#93a1a1",
	plugins = {
		default = false,
		["nvim-mini/mini.nvim"] = true,
		["williamboman/mason.nvim"] = true,
	},
})

-- mini.icons
local MiniIcons = require("mini.icons")
MiniIcons.setup()
MiniIcons.mock_nvim_web_devicons()
MiniIcons.tweak_lsp_kind()

-- mini.misc
local MiniMisc = require("mini.misc")
MiniMisc.setup()
MiniMisc.setup_termbg_sync()
MiniMisc.setup_restore_cursor()

mini.flatten({
	win = {
		zoom = function()
			MiniMisc.zoom()
		end,
		resize = function()
			MiniMisc.resize_window()
		end,
	},
})
