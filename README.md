# Neovim Configuration

Minimal Neovim (0.12+) configuration built around `vim.pack` and `mini.nvim`.

## Installation (macOS)

```sh
brew install neovim tree-sitter
git clone https://github.com/cyrusn/nvim.git ~/.config/nvim
nvim
```

Plugins and lockfile revisions are managed via Neovim's built-in `vim.pack`
(`nvim-pack-lock.json`). Language servers and formatters are installed
automatically via Mason on first launch.

`nvim-treesitter` is used only to install and update the configured language
parsers; Neovim's built-in Treesitter APIs handle highlighting and folding.
The `tree-sitter` CLI is required for parser installation.

## Layout

- `init.lua` — leader keys and auto-loader for `lua/config/` and `lua/plugins/`
- `lua/config/` — options, keymaps, autocommands, and submodule loader
- `lua/plugins/` — plugin setups (`mini/` holds core, UI, workflow, and editing modules)

## Entry Points

Leader is `<Space>`. Press a prefix (`<Space>`, `g`, `s`, `[`, `]`, `\`) to see
live keymap hints via `mini.clue`.

- `<leader>p` — Command Palette (all pickers, Git, LSP, buffer, window, and system actions)
- `<leader><space>` — Find files
- `<leader>/` — Live grep
- `<leader>,` — Buffers
- `<leader>e` — File explorer
- `<leader>f` — Format buffer/selection
