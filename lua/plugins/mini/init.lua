-- Plugin and shared picker registry
vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

local M = {}
local MiniPick = require("mini.pick")
local excluded = {}

-- Picker action normalization
local function resolve_action(name, action)
	if type(action) == "string" then
		local command = action:match("^<[cC][mM][dD]>(.-)<[cC][rR]>$") or action
		assert(command:match("%S"), "Expected a non-empty command for action: " .. name)
		return function()
			return vim.cmd(command)
		end
	end
	assert(type(action) == "function", "Expected a function or command string for action: " .. name)
	return action
end

local function resolve_actions(prefix, actions)
	assert(type(actions) == "table", "Expected a table of actions for: " .. prefix)
	local resolved = {}

	for key, scope in pairs(actions) do
		if type(key) == "number" then
			assert(key > 0 and key == math.floor(key), "Expected a positive integer scope index for: " .. prefix)
			assert(type(scope) == "string" and scope:match("%S"), "Expected a non-empty scope for: " .. prefix)
			assert(not prefix:match("%s"), "Picker name must not contain whitespace: " .. prefix)
			local command = string.format("Pick %s scope=%q", prefix, scope)
			resolved[scope] = function()
				return vim.cmd(command)
			end
		else
			assert(type(key) == "string" and key:match("%S"), "Expected a non-empty action name for: " .. prefix)
		end
	end

	for name, action in pairs(actions) do
		if type(name) == "string" then
			resolved[name] = resolve_action(name, action)
		end
	end
	return resolved
end

local function resolve_batch(batch)
	assert(type(batch) == "table", "Expected a table of picker actions")
	local resolved = {}
	for prefix, actions in pairs(batch) do
		assert(type(prefix) == "string" and prefix:match("%S"), "Expected a non-empty action prefix")
		if type(actions) ~= "table" then
			resolved[prefix] = resolve_action(prefix, actions)
		else
			resolved[prefix] = resolve_actions(prefix, actions)
		end
	end
	return resolved
end

local function resolve_exclusions(opts)
	assert(opts == nil or type(opts) == "table", "Expected an options table")
	local names = {}
	if opts ~= nil then
		for key in pairs(opts) do
			assert(key == "exclude", "Unknown option: " .. tostring(key))
		end
		if opts.exclude ~= nil then
			names = opts.exclude
		end
	end
	assert(type(names) == "table" and vim.islist(names), "Expected exclude to be a list of registry names")
	for _, name in ipairs(names) do
		assert(type(name) == "string" and name:match("%S"), "Expected a non-empty registry name in exclude")
	end
	return names
end

-- Flattened picker entries
function M.flatten(batch, opts)
	local resolved = resolve_batch(batch)
	local exclusions = resolve_exclusions(opts)
	local prefixes = vim.tbl_keys(resolved)
	table.sort(prefixes)
	for _, prefix in ipairs(prefixes) do
		if type(resolved[prefix]) == "function" then
			MiniPick.registry[prefix] = resolved[prefix]
		else
			for name, action in pairs(resolved[prefix]) do
				MiniPick.registry[prefix .. "_" .. name] = action
			end
		end
	end
	for _, name in ipairs(exclusions) do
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

M.flatten({
	health = "<cmd>checkhealth<cr>",
	restart = "<cmd>restart<cr>",
	update = "<cmd>lua vim.pack.update()<cr>",
	format = "<cmd>lua vim.lsp.buf.format({ async = true })<cr>",
})

return M
