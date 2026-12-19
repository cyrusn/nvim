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
- `lua/config/submodules.lua` loads the configured plugin subdirectories,
  loading each directory's `init.lua` first.
- `lua/plugins/mini/` groups Mini.nvim configuration into `init.lua`,
  `edit.lua`, `appearence.lua`, and `workflow.lua`, with keymaps and picker
  entries next to their related module setup.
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
- MiniBufremove exposes buffer deletion actions in the `<leader>p` picker.
- MiniFiles provides the explorer at `<leader>e`. Snacks provides Lazygit
  (`<leader>gg`), scratch
  buffers (`<leader>b.`, `<leader>bs`), a terminal (`<leader>ut`), indentation
  guides, the status column, notifications and UI toggles. `<leader>shn`
  opens notification history.
- Which-key shows keymap hints; `<leader>?` shows buffer-local keymaps.
- `<leader>lp` updates plugins, `<leader>ld` deletes a plugin interactively,
  and `<leader>lh` opens health checks.

### Adding picker entries

Loaded feature modules can add individual or grouped actions to `<leader>p`:

```lua
local mini = require("plugins.mini")
mini.flatten({
  example = {
    action = function() print("Example action") end,
    command = "<cmd>echo 'Example command'<cr>",
  },
  list = { "quickfix", "location" },
})
mini.group({
  history = {
    "cmd",
    "search",
    custom = "<cmd>echo 'Example command'<cr>",
  },
}, { exclude = { "history", "registry" } })
```

This registers `example_action`, `list_quickfix`, `list_location`, and the
`+history` group. Unnamed strings are scopes for the picker named by the
table key; named strings are Ex commands (plain or `<cmd>...<cr>`), and
named functions are callbacks. Named actions override scopes with the same
name. Registry entries with matching names are overwritten. Either helper
accepts an optional `exclude` list of exact registry names to hide from
`<leader>p`; exclusions accumulate across calls and do not remove entries
from `:Pick`. Include the `+` when excluding a group. Grouped actions are
sorted by name and run after the picker closes. Register after
`mini/workflow.lua` initializes MiniPick.

## Git

MiniGit provides `:Git`; MiniDiff provides hunk signs and actions. `[h` and
`]h` move between hunks; `<leader>gs` stages and `<leader>gr` resets the
current hunk. Buffer Git actions and the hunk overlay toggle are available
as `git_*` entries in `<leader>p`.

## Language support

Mason installs configured language servers, including Lua, JavaScript,
TypeScript, Go, HTML, Emmet and Python (`basedpyright`); `<leader>lm` opens
Mason. Blink supplies LSP completion capabilities. Treesitter provides syntax
highlighting for installed parsers.

LSP mappings include `K` for hover, `gd` for definition, `gD` for declaration,
`gr` for references, `<leader>rn` for rename, `<leader>ca` for code actions,
`[d` / `]d` for diagnostics, and `gl` for line diagnostics.

## Sessions

MiniSessions saves a project-root-based session on exit. Use the `session_*`
entries in `<leader>p` to load, select, delete, or restart sessions.

## Formatting

`<leader>cf` formats the current buffer or selection with Conform, falling
back to LSP formatting. Configuration is in `lua/plugins/conform.lua`.
Configured external formatters include Stylua, Prettier, markdownlint,
goimports, gofmt, clang-format, beautysh, fish_indent, sql_formatter and
yamlfmt.
