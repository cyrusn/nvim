# Neovim Configuration

Minimal Neovim (0.12+) configuration built around `vim.pack` and `mini.nvim`.

## Installation (macOS)

```sh
brew install neovim tree-sitter
git clone https://github.com/cyrusn/nvim.git ~/.config/nvim
nvim
```

Plugins and lockfile revisions are managed via Neovim's built-in `vim.pack`
(`nvim-pack-lock.json`). Nothing is auto-installed on startup: install and
update language servers and formatters on demand via `:Mason` (`U` to update
all). Any language server installed via Mason is automatically enabled by
`mason-lspconfig` using `nvim-lspconfig` recipes and Neovim's built-in LSP
defaults.

Neovim's built-in Treesitter runtime handles bundled parsers (`c`, `diff`,
`lua`, `markdown`, `vim`, `vimdoc`), highlighting, and folding out of the box.
`nvim-treesitter` is available for installing additional parsers on demand with
`:TSInstall <lang>` (requires the `tree-sitter` CLI).

## Layout

- `init.lua` — leader keys and entry point for `lua/config/` and `lua/plugins/`
- `lua/config/` — pure Neovim options, keymaps, and autocommands
- `lua/plugins/` — `init.lua` installs all plugins via `vim.pack.add` and loads each plugin config (`conform`, `copilot`, `mason`, `mini`, `palette`, `treesitter`)

## Entry Points

Leader is `<Space>`. Press a prefix (`<Space>`, `g`, `s`, `[`, `]`, `\`) to see
live keymap hints via `mini.clue`.

- `<leader>p` — Command Palette (all pickers, Git, LSP, buffer, window, and system actions)
- `<leader><space>` — Find files
- `<leader>/` — Live grep
- `<leader><tab>` — Resume last picker
- `<leader>e` — File explorer
- `<leader>f` — Format buffer/selection
