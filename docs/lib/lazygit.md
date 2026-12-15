# `lib.lazygit`

[English](lazygit.md) | [简体中文](lazygit.zh-CN.md)

[Back to libraries](libraries.md)

`lib.lazygit` launches LazyGit through `lib.terminal` and generates theme and Neovim remote-edit integration settings. The module is set up in [lua/config/lib/init.lua](../../lua/config/lib/init.lua); `<leader>gg` calls `open()` from [terminal keymaps](../../lua/config/keymaps/terminal.lua).

## Setup and use

```lua
require('lib.lazygit').setup({
  configure = true,
  win = { position = 'float', style = 'terminal' },
})

local lazygit = require('lib.lazygit')
lazygit.open({ cwd = vim.fn.getcwd() })
lazygit.log()
lazygit.log_file()
```

`open()` also accepts `args`, `cwd`, and terminal options. `log()` defaults to the repository log view. `log_file()` uses the current named file and its directory; it returns `nil` with a warning for an unnamed buffer. The module is callable as `lazygit(opts)`, equivalent to `open(opts)`.

## Configuration

`setup()` establishes defaults and per-call options override them. `configure` defaults to true. The local defaults select Neovim remote editing, Nerd Font v3, and write the generated theme under Neovim's cache directory. `config` adds LazyGit configuration values; `theme` maps LazyGit theme keys to Neovim highlight groups or colors; `theme_path` chooses the generated theme file.

When configured, the integration updates the theme after `ColorScheme` and `ThemeApply` events, preserves an existing LazyGit config through `LG_CONFIG_FILE`, and adds the generated theme. Set `configure = false` to skip these integration changes.

## Limits

The external `lazygit` executable must be installed and available on `$PATH`. `log_file()` requires a named current buffer. Each launch opens a new terminal via `lib.terminal`.

## Sources

- [Implementation](../../lua/lib/lazygit/init.lua), [defaults](../../lua/lib/lazygit/config.lua)
- [Setup](../../lua/config/lib/init.lua), [keymap](../../lua/config/keymaps/terminal.lua)
- Upstream reference: [lazygit.nvim README](https://github.com/aevre/lazygit.nvim/blob/main/README.md)
