vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })
local MiniPick = require("mini.pick")

local M = { first = { "pick", "extra" } }

local function resolve_actions(actions)
	assert(type(actions) == "table", "Expected a table of actions")
	local resolved = {}
	for name, action in pairs(actions) do
		assert(type(name) == "string" and name ~= "", "Expected a non-empty action name")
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
	return resolved
end

function M.flatten(prefix, actions)
	assert(type(prefix) == "string" and prefix ~= "", "Expected a non-empty action prefix")
	local registry = MiniPick.registry
	for name, action in pairs(resolve_actions(actions)) do
		registry[prefix .. "_" .. name] = action
	end
end

function M.group(prefix, actions)
	assert(type(prefix) == "string" and prefix ~= "", "Expected a non-empty group name")
	local resolved = resolve_actions(actions)
	local items = vim.tbl_keys(resolved)
	table.sort(items)
	MiniPick.registry[prefix] = function()
		return MiniPick.start({
			source = {
				name = prefix,
				items = items,
				choose = function(item)
					vim.schedule(resolved[item])
				end,
			},
		})
	end
end

return M
