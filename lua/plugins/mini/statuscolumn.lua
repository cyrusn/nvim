local statuscolumn = require("mini.statuscolumn")

statuscolumn.setup({
	content = statuscolumn.gen_content.main({
		{ sep = "  " },
		{ pos = "cursor", sep = "   " },
		{ win = "inactive", sep = "   " },
	}),
})
