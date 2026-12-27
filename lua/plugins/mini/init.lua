-- Plugin and shared picker registry
vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

local M = {}
local MiniPick = require("mini.pick")
local excluded = {}

-- Action wrappers (all return a function)
function M.cmd(command)
	assert(type(command) == "string" and command:match("%S"), "Expected a non-empty command")
	return function()
		return vim.cmd(command)
	end
end

function M.prompt(command)
	assert(type(command) == "string" and command:match("%S"), "Expected a non-empty command")
	return function()
		vim.schedule(function()
			vim.api.nvim_feedkeys(":" .. command .. " ", "n", false)
		end)
	end
end

function M.func(fn, ...)
	assert(type(fn) == "function", "Expected a function")
	local n_args, args = select("#", ...), { ... }
	return function(...)
		local n_extra = select("#", ...)
		if n_extra == 0 then
			return fn(unpack(args, 1, n_args))
		end
		local call_args = {}
		for i = 1, n_args do
			call_args[i] = args[i]
		end
		for i = 1, n_extra do
			call_args[n_args + i] = select(i, ...)
		end
		return fn(unpack(call_args, 1, n_args + n_extra))
	end
end

-- Register actions into the Command Palette (MiniPick.registry)
function M.palette(actions, opts)
	for prefix, action in pairs(actions) do
		if type(action) == "function" then
			MiniPick.registry[prefix] = action
		else
			assert(type(action) == "table", "Expected function or table for: " .. prefix)
			for name, fn in pairs(action) do
				assert(type(fn) == "function", "Expected function for: " .. prefix .. "_" .. name)
				MiniPick.registry[prefix .. "_" .. name] = fn
			end
		end
	end
	for _, name in ipairs(opts and opts.exclude or {}) do
		excluded[name] = true
	end
end

local modules = { "core", "ui", "workflow", "edit" }

-- Modules and registry picker
function M.setup()
	for _, mod in ipairs(modules) do
		require("plugins.mini." .. mod)
	end

	MiniPick.registry.registry = function()
		local mode = vim.fn.mode()
		if mode == "v" or mode == "V" or mode == "\22" then
			local l1, l2 = vim.fn.line("v"), vim.fn.line(".")
			M.selection = { line_start = math.min(l1, l2), line_end = math.max(l1, l2) }
			vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
		else
			M.selection = nil
		end

		local items = vim.tbl_filter(function(name)
			return not excluded[name]
		end, vim.tbl_keys(MiniPick.registry))
		table.sort(items)

		local source = { items = items, name = "Command Palette", choose = function() end }
		local chosen_picker_name = MiniPick.start({ source = source })
		if chosen_picker_name == nil then
			M.selection = nil
			return
		end
		local ok, result = pcall(MiniPick.registry[chosen_picker_name])
		M.selection = nil
		if not ok then
			error(result)
		end
		return result
	end
end

M.palette({
	health = M.cmd("checkhealth"),
	restart = M.cmd("wa | restart"),
	update = vim.pack.update,
	format = M.cmd("lua vim.lsp.buf.format({ async = true })"),
	buf = {
		write = M.cmd("write"),
		write_all = M.cmd("wall"),
	},
	git = {
		lazygit = M.cmd("terminal lazygit"),
	},
})

return M
