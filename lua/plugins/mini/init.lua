-- Plugin and shared picker registry
vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

local M = {}
local MiniPick = require("mini.pick")
local excluded = {}

-- Picker action normalization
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
			if type(action) == "string" then
				local command = action:match("^<[cC][mM][dD]>(.-)<[cC][rR]>$") or action
				assert(command:match("%S"), "Expected a non-empty command for action: " .. name)
				resolved[name] = function()
					return vim.cmd(command)
				end
			else
				assert(type(action) == "function", "Expected a function or command string for action: " .. name)
				resolved[name] = action
			end
		end
	end
	return resolved
end

local function resolve_batch(batch)
	assert(type(batch) == "table", "Expected a table of picker actions")
	local resolved = {}
	for prefix, actions in pairs(batch) do
		assert(type(prefix) == "string" and prefix:match("%S"), "Expected a non-empty action prefix")
		resolved[prefix] = resolve_actions(prefix, actions)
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

local function exclude_names(names)
	for _, name in ipairs(names) do
		excluded[name] = true
	end
end

-- Flattened and grouped picker entries
function M.flatten(batch, opts)
	local resolved = resolve_batch(batch)
	local exclusions = resolve_exclusions(opts)
	local prefixes = vim.tbl_keys(resolved)
	table.sort(prefixes)
	for _, prefix in ipairs(prefixes) do
		for name, action in pairs(resolved[prefix]) do
			MiniPick.registry[prefix .. "_" .. name] = action
		end
	end
	exclude_names(exclusions)
end

function M.group(batch, opts)
	local resolved = resolve_batch(batch)
	local exclusions = resolve_exclusions(opts)
	for prefix, actions in pairs(resolved) do
		local items = vim.tbl_keys(actions)
		table.sort(items)
		MiniPick.registry["+" .. prefix] = function()
			return MiniPick.start({
				source = {
					name = prefix,
					items = items,
					choose = function(item)
						vim.schedule(actions[item])
					end,
				},
			})
		end
	end
	exclude_names(exclusions)
end

-- Registry picker
function M.setup()
	MiniPick.registry.registry = function()
		local items = vim.tbl_filter(function(name)
			return not excluded[name]
		end, vim.tbl_keys(MiniPick.registry))
		table.sort(items)

		local source = { items = items, name = "Registry", choose = function() end }
		local chosen_picker_name = MiniPick.start({ source = source })
		if chosen_picker_name == nil then
			return
		end
		return MiniPick.registry[chosen_picker_name]()
	end
end

return M
