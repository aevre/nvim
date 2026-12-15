# `lib.terminal`

[English](terminal.md) | [简体中文](terminal.zh-CN.md)

[Back to libraries](libraries.md)

`lib.terminal` runs reusable commands in floating or split Neovim terminals. It is configured in [lua/config/lib/init.lua](../../lua/config/lib/init.lua) and used by [terminal keymaps](../../lua/config/keymaps/terminal.lua), [project tasks](../../lua/config/lib/task.lua), and LazyGit.

## Setup and use

```lua
require('lib.terminal').setup({
  win = { style = 'terminal' },
})

local terminal = require('lib.terminal')
terminal.toggle({ 'git', 'status' }, { cwd = vim.fn.getcwd() })
terminal.open('make test', { win = { position = 'bottom' }, count = 1 })
terminal.select()
```

Commands may be a shell string or an argv array. Use arrays when arguments must not be shell-parsed. `setup()` sets defaults; call options override them.

## API

- `open(cmd?, opts?)` always creates a terminal.
- `get(cmd?, opts?)` returns a matching terminal and a `created` flag. Set `create = false` to only look up.
- `toggle(cmd?, opts?)` hides or opens a matching terminal.
- `focus(cmd?, opts?)` focuses a matching terminal, hiding it if already focused.
- `list()` returns valid terminals; `select()` presents them through `vim.ui.select()`.
- `tid(cmd?, opts?)` computes the reuse ID. Reuse depends on command, cwd, environment, and count.
- `parse(command)` parses a shell command; `colorize()` applies terminal output highlighting.

Useful options include `win`, `cwd`, `env`, `count`, `shell`, `interactive`, `start_insert`, `auto_insert`, and `auto_close`. `interactive` defaults to true and controls the three insert/close behaviors. Terminal window styling and keys come from `lib.win`'s `terminal` style. This configuration sets `jk` to leave terminal mode and `q` to hide the window.

## Limits

`open()` does not reuse terminals. Use `toggle()` or `get()` when reuse is wanted. Reuse identity includes cwd, environment, and count, so changing any of them selects a different terminal. Terminal windows require the configured `lib.win` integration.

## Sources

- [Implementation](../../lua/lib/terminal/init.lua), [types](../../lua/lib/terminal/types.lua)
- [Setup](../../lua/config/lib/init.lua), [keymaps](../../lua/config/keymaps/terminal.lua), [task caller](../../lua/config/lib/task.lua)
- Upstream reference: [terminal.nvim README](https://github.com/aevre/terminal.nvim/blob/main/README.md)
