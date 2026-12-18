local indentscope = require("mini.indentscope")

indentscope.setup({
	symbol = "│",
	draw = {
		delay = 0,
		animation = indentscope.gen_animation.none(),
	},
})
