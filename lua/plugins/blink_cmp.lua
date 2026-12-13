vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "blink.cmp" and (kind == "install" or kind == "update") then
			require("blink.cmp").download({ force = true, tags = "*" }):pwait()
		end
	end,
})

vim.pack.add({
	"https://github.com/saghen/blink.cmp",
	"https://github.com/saghen/blink.lib",
	"https://github.com/rafamadriz/friendly-snippets",
})

local cmp = require("blink.cmp")

cmp.setup({
	keymap = {
		preset = "default",
		["<C-Space>"] = false,
		["<C-s>"] = { "show", "show_documentation", "hide_documentation" },
		["<TAB>"] = false,
	},
	signature = { enabled = true },
	fuzzy = { implementation = "prefer_rust" },
	completion = {
		menu = {
			auto_show = true,
			border = "rounded",
		},
		documentation = {
			auto_show = true,
			window = {
				border = "rounded",
			},
		},
	},
})
