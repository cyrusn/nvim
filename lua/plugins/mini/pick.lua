local MiniPick = require("mini.pick")
local mini = require("plugins.mini")

MiniPick.setup({
	mappings = {
		refine = "<C-y>",
		refine_marked = "<C-q>",
	},
})

MiniPick.registry.registry = function()
	local exclude = { "lsp", "list", "registry", "resume" }

	local items = vim.tbl_filter(function(name)
		return not vim.tbl_contains(exclude, name)
	end, vim.tbl_keys(MiniPick.registry))

	table.sort(items)

	local source = { items = items, name = "Registry", choose = function() end }
	local chosen_picker_name = MiniPick.start({ source = source })
	if chosen_picker_name == nil then
		return
	end
	return MiniPick.registry[chosen_picker_name]()
end

vim.keymap.set("n", "<leader>,", MiniPick.builtin.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>/", MiniPick.builtin.grep_live, { desc = "Grep" })
vim.keymap.set({ "n", "v" }, "<leader>p", MiniPick.registry.registry, { desc = "Pickers" })
vim.keymap.set("n", "<leader><tab>", MiniPick.builtin.resume, { desc = "Pickers Resume" })
vim.keymap.set("n", "<leader><space>", MiniPick.builtin.files, { desc = "Find Files" })

local function scoped(name, picker, scopes)
	assert(type(picker) == "function", "Unknown picker: " .. name)
	local actions = {}
	for k, v in pairs(scopes) do
		local suffix = type(k) == "number" and v or k
		actions[suffix] = function(local_opts)
			local resolved = type(v) == "function" and v() or v
			local base_opts = type(resolved) == "table" and resolved or { scope = resolved }
			return picker(vim.tbl_extend("force", base_opts, local_opts or {}))
		end
	end
	mini.flatten(name, actions)
end

scoped("grep", MiniPick.builtin.grep, {
	word = function()
		return { pattern = vim.fn.expand("<cword>") }
	end,
})

return { scoped = scoped }
