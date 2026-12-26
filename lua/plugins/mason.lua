vim.pack.add({
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/neovim/nvim-lspconfig",
})

local ok_completion, mini_completion = pcall(require, "mini.completion")
if ok_completion then
	vim.lsp.config("*", {
		capabilities = mini_completion.get_lsp_capabilities(),
	})
end

local lsp_servers = {
	lua_ls = {
		settings = {
			Lua = {
				diagnostics = {
					globals = {
						"vim",
						"require",
						"MiniCompletion",
						"MiniExtra",
						"MiniVisits",
						"MiniPick",
						"MiniSessions",
						"MiniSnippets",
					},
				},
				workspace = {
					checkThirdParty = false,
					library = {
						vim.env.VIMRUNTIME,
						vim.fn.stdpath("data") .. "/site/pack/core/opt/mini.nvim/lua",
					},
				},
				codeLens = { enable = true },
			},
		},
	},
	eslint = {
		settings = {
			nodePath = "/opt/homebrew/lib/node_modules",
		},
	},
	emmet_ls = {
		filetypes = {
			"css",
			"eruby",
			"html",
			"javascript",
			"javascriptreact",
			"less",
			"sass",
			"scss",
			"svelte",
			"pug",
			"typescriptreact",
			"vue",
		},
	},
	html = {
		filetypes = { "html", "templ" },
		init_options = {
			configurationSection = { "html", "css", "javascript" },
			embeddedLanguages = {
				css = true,
				javascript = true,
			},
			provideFormatter = true,
		},
	},
	ts_ls = {
		settings = {
			javascript = {
				implicitProjectConfiguration = {
					checkJs = true,
				},
			},
		},
	},
	gopls = {},
	basedpyright = {},
}

local set_keymap = function()
	local ok, mini = pcall(require, "plugins.mini")
	if ok then
		mini.flatten({
			sys = { mason = "<cmd>Mason<cr>" },
		})
	else
		vim.keymap.set("n", "<leader>lm", "<cmd>Mason<cr>", { desc = "Mason" })
	end
end

set_keymap()

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("cyrusn_lsp_keymaps", { clear = true }),
	callback = function(event)
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
		end

		map("n", "gd", vim.lsp.buf.definition, "Definition")
		map("n", "gD", vim.lsp.buf.declaration, "Declaration")
		map("n", "gl", vim.diagnostic.open_float, "Line Diagnostics")
		map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature Help")
	end,
})

require("mason").setup({})

require("mason-lspconfig").setup({
	automatic_enable = false,
})

local lsp_server_names = vim.tbl_keys(lsp_servers)
local formatters = {
	"beautysh",
	"clang-format",
	"goimports",
	"markdownlint",
	"prettier",
	"sql-formatter",
	"stylua",
	"yamlfmt",
}
local ensure_installed = vim.list_extend(vim.deepcopy(lsp_server_names), formatters)

local enabled_servers = {}

local external_commands = {
	lua_ls = "lua-language-server",
	eslint = "vscode-eslint-language-server",
	emmet_ls = "emmet-language-server",
	html = "vscode-html-language-server",
	ts_ls = "typescript-language-server",
	gopls = "gopls",
	basedpyright = "basedpyright-langserver",
}

local function is_server_available(server, server_config)
	local cmd = server_config and server_config.cmd
	if type(cmd) == "table" then
		local executable = cmd[1]
		return type(executable) == "string" and vim.fn.executable(executable) == 1
	end

	if type(cmd) == "function" then
		local external = external_commands[server]
		if external and vim.fn.executable(external) == 1 then
			return true
		end

		local package = require("mason-lspconfig").get_mappings().lspconfig_to_package[server]
		if package then
			local ok, mason_package = pcall(require("mason-registry").get_package, package)
			return ok and mason_package:is_installed()
		end
	end

	return false
end

local function enable_available_servers()
	local unavailable = {}
	for _, server in ipairs(lsp_server_names) do
		local server_config = vim.lsp.config[server]
		if not enabled_servers[server] then
			if is_server_available(server, server_config) then
				vim.lsp.enable(server)
				enabled_servers[server] = true
			else
				unavailable[#unavailable + 1] = server
			end
		end
	end
	return unavailable
end

local installer_errors = {}
local original_notify
local filtered_notify

local function report_install_result()
	if filtered_notify and vim.notify == filtered_notify then
		vim.notify = original_notify
	end
	filtered_notify = nil

	local unavailable = enable_available_servers()
	local failed_packages = {}
	for _, message in ipairs(installer_errors) do
		failed_packages[#failed_packages + 1] = message:gsub(": failed to install$", "")
	end
	installer_errors = {}

	if #failed_packages == 0 and #unavailable == 0 then
		return
	end

	local details = {}
	if #failed_packages > 0 then
		details[#details + 1] = "install failed: " .. table.concat(failed_packages, ", ")
	end
	if #unavailable > 0 then
		details[#details + 1] = "LSP unavailable: " .. table.concat(unavailable, ", ")
	end
	vim.notify(table.concat(details, "; "), vim.log.levels.WARN, { title = "Mason" })
end

vim.api.nvim_create_autocmd("User", {
	group = vim.api.nvim_create_augroup("cyrusn_mason_install_notifications", { clear = true }),
	pattern = "MasonToolsStartingInstall",
	callback = function()
		installer_errors = {}
		original_notify = vim.notify
		filtered_notify = function(message, level, opts)
			if opts and opts.title == "mason-tool-installer" and level == vim.log.levels.ERROR then
				installer_errors[#installer_errors + 1] = tostring(message)
				return
			end
			return original_notify(message, level, opts)
		end
		vim.notify = filtered_notify
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = vim.api.nvim_create_augroup("cyrusn_mason_install_complete", { clear = true }),
	pattern = "MasonToolsUpdateCompleted",
	callback = report_install_result,
})

require("mason-tool-installer").setup({
	ensure_installed = ensure_installed,
	run_on_start = true,
})

for server, config in pairs(lsp_servers) do
	vim.lsp.config(server, config)
end

enable_available_servers()
