# Neovim configuration

## Installation (macOS)

Neovim 0.12 or newer is required. Plugin installation and updates use
Neovim's built-in `vim.pack`. Install the `tree-sitter` CLI to enable parser
installation.

```sh
brew install neovim tree-sitter
git clone https://github.com/cyrusn/nvim.git ~/.config/nvim
nvim ~/.config/nvim/
```

## Structure

- `init.lua` sets the leader keys and loads top-level `lua/config/*.lua` and
  `lua/plugins/*.lua` modules.
- `lua/config/submodules.lua` initializes configured plugin subdirectories
  (`lua/plugins/mini/`).
- `lua/plugins/mini/init.lua` installs `mini.nvim`, provides the shared
  `MiniPick` registry helper (`flatten`), and loads the module groups in
  explicit order: `core.lua` (basics, hues, icons), `ui.lua` (statuscolumn,
  indentscope, hipatterns, notify, cmdline, input, clue), `workflow.lua`
  (pick, extra, files, bufremove, bracketed, git, diff, sessions, visits), and
  `edit.lua` (ai, move, snippets, completion, keymap).
- `nvim-pack-lock.json` records plugin revisions.

## Plugins and keymaps

The leader key is Space.

- **Completion, snippets & Copilot**: `mini.completion` provides LSP and
  fallback completion plus signature help, backed by `mini.snippets` and
  `friendly-snippets`. `mini.keymap` wires `<Tab>` / `<S-Tab>` / `<CR>` across
  snippets and the completion menu; `<C-y>` accepts the completion menu when
  visible or accepts a `copilot.vim` suggestion otherwise.
- **Command Palette & pickers**: `mini.pick` and `mini.extra` provide file,
  grep, buffer, Git, diagnostic and LSP pickers. Use `<leader><space>` for
  files, `<leader>/` for live grep, `<leader>,` for buffers, `<leader>p` for
  the Command Palette, and `<leader><tab>` to resume the last picker.
- **Navigation & buffers**: `mini.files` provides the file explorer at
  `<leader>e`. `mini.bufremove` exposes `buf_write`, `buf_write_all`,
  `buf_delete`, and `buf_delete_others` in `<leader>p`. `mini.visits` tracks
  core files (`[[` / `]]` to cycle, `visit_*` in `<leader>p`). `mini.bracketed`
  handles `[`/`]` navigation (including `[d`/`]d` diagnostics with cursor float;
  `[i`/`]i` belong to `mini.indentscope`).
- **UI & hints**: `mini.hues` provides the color scheme, `mini.icons` provides
  file and LSP kind icons, `mini.statusline` renders the statusline with
  relative paths, `mini.statuscolumn` and `mini.indentscope` style the gutter
  and indent scopes, `mini.hipatterns` highlights `TODO`/`FIXME`/`HACK`/`NOTE`
  and hex colors, `mini.notify` handles notifications (`notify_history` in
  `<leader>p`), `mini.cmdline` and `mini.input` enhance prompts, and `mini.clue`
  shows keymap hints. Spell checking is enabled automatically for prose
  filetypes (`markdown`, `gitcommit`, `text`) and toggled anywhere with `\s`.
- **System actions**: `sys_update`, `sys_health`, `sys_restart`, and
  `sys_mason` are available via `<leader>p`.

### Adding picker entries

Loaded modules can add flattened actions to `<leader>p`:

```lua
local mini = require("plugins.mini")
mini.flatten({
  example = {
    action = function() print("Example action") end,
    command = "<cmd>echo 'Example command'<cr>",
  },
  list = { "quickfix", "location" },
  lazygit = "<cmd>terminal lazygit<cr>",
}, { exclude = { "list", "registry" } })
```

This registers `example_action`, `list_quickfix`, `list_location`, and
`lazygit`. Top-level commands and functions are registered under their own
names. Unnamed strings are scopes for the picker named by the table key; named
strings are Ex commands (plain or `<cmd>...<cr>`), and named functions are
callbacks. Optional `exclude` hides exact registry names from `<leader>p`
without removing them from `:Pick`.

## Git

`mini.git` provides `:Git` and `show_at_cursor`; `mini.diff` provides hunk signs
and operators (`gh` / `gH`, `[h` / `]h`). Git actions (`git_stage`,
`git_stage_selection`, `git_unstage`, `git_reset`, `git_reset_selection`,
`git_diff`, `git_diff_staged`, `git_blame`, `git_overlay`, `git_show_cursor`,
`git_lazygit`) are available in `<leader>p` (in Visual mode, `*_selection` acts
on the selected lines).

## Language support

Mason installs configured language servers (Lua, JavaScript, TypeScript, Go,
HTML, Emmet, Python `basedpyright`) and standalone formatters; open Mason via
`<leader>p` (`sys_mason`). `mini.completion` supplies LSP completion
capabilities with fuzzy matching. Treesitter provides syntax highlighting and
folding for installed parsers.

LSP mappings include Neovim's built-in `K` (hover) and `gr*` (`grn` rename,
`gra` code action, `grr` references, `gri` implementation, `grt` type
definition), plus `gd` (definition), `gD` (declaration), `gl` (line
diagnostics), and `<C-k>` (Insert-mode signature help). Additional LSP actions
live under `lsp_*` in `<leader>p`.

## Sessions

`mini.sessions` saves a project-root-based session on exit when a normal file
buffer is open. Use the `session_*` entries in `<leader>p` to load, select, or
delete sessions.

## Formatting

`<leader>f` formats the current buffer or selection with Conform, falling back
to LSP formatting. Configuration is in `lua/plugins/conform.lua`. Configured
external formatters include Stylua, Prettier, markdownlint, goimports, gofmt,
clang-format, beautysh, fish_indent, sql_formatter and yamlfmt.
