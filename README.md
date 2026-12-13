# Neovim configuration

## Installation (macOS)

Neovim 0.12 or newer is required. Plugin installation and updates use
Neovim's built-in `vim.pack`; Blink downloads a fuzzy-matcher binary when it
is installed or updated. Install the `tree-sitter` CLI to enable parser
installation.

```sh
brew install neovim tree-sitter
git clone https://github.com/cyrusn/nvim.git ~/.config/nvim
nvim ~/.config/nvim/
```

## Structure

- `init.lua` sets the leader keys and loads top-level `lua/config/*.lua` and
  `lua/plugins/*.lua` modules.
- `lua/config/submodules.lua` loads the configured plugin subdirectories;
  MiniNotify is retained but skipped in favor of Snacks notifications.
- `lua/plugins/mini/` contains the Mini.nvim module configuration.
- `lua/plugins/snacks.lua` configures Snacks and its mappings and toggles.
- `nvim-pack-lock.json` records plugin revisions.

## Plugins and keymaps

The leader key is Space.

- Blink.cmp provides completion, documentation and signature help; `<C-s>`
  shows completion or toggles its documentation. Its `<Tab>` mapping is
  disabled, leaving Copilot Vim's default mapping available for ghost-text
  acceptance. Friendly snippets are installed as a Blink source.
- MiniPick and MiniExtra provide file, grep, buffer, Git, diagnostic and LSP
  pickers. Use `<leader><space>` for files, `<leader>/` for live grep,
  `<leader>,` for buffers, `<leader>p` for picker selection and
  `<leader><tab>` to resume a picker.
- MiniFiles provides the explorer at `<leader>e`. Snacks provides buffer
  deletion (`<leader>bd`, `<leader>bo`), Lazygit (`<leader>gg`), scratch
  buffers (`<leader>b.`, `<leader>bs`), a terminal (`<leader>ut`), indentation
  guides, the status column, notifications and UI toggles. `<leader>shn`
  opens notification history.
- Which-key shows keymap hints; `<leader>?` shows buffer-local keymaps.
- `<leader>lp` updates plugins, `<leader>ld` deletes a plugin interactively,
  and `<leader>lh` opens health checks.

## Git

MiniGit provides `:Git`; MiniDiff provides hunk signs and actions. `[h` and
`]h` move between hunks; `<leader>gs` stages and `<leader>gr` resets the
current hunk. `<leader>gp` toggles the hunk overlay. `<leader>gS`,
`<leader>gR`, and `<leader>gu` stage, reset, and unstage the current buffer;
`<leader>gB` opens a vertical blame view.

## Language support

Mason installs configured language servers, including Lua, JavaScript,
TypeScript, Go, HTML, Emmet and Python (`basedpyright`); `<leader>lm` opens
Mason. Blink supplies LSP completion capabilities. Treesitter provides syntax
highlighting for installed parsers.

LSP mappings include `K` for hover, `gd` for definition, `gD` for declaration,
`gr` for references, `<leader>rn` for rename, `<leader>ca` for code actions,
`[d` / `]d` for diagnostics, and `gl` for line diagnostics.

## Sessions

MiniSessions saves a project-root-based session on exit. `<leader>ql` loads
the current project's session; `<leader>qs` selects one and `<leader>qd`
selects one to delete.

## Formatting

`<leader>cf` formats the current buffer or selection with Conform, falling
back to LSP formatting. Configuration is in `lua/plugins/conform.lua`.
Configured external formatters include Stylua, Prettier, markdownlint,
goimports, gofmt, clang-format, beautysh, fish_indent, sql_formatter and
yamlfmt.
