# `lib.cmdline`

[English](cmdline.md) | [简体中文](cmdline.zh-CN.md)

[Back to libraries](libraries.md)

`lib.cmdline` renders Neovim command-line input and completion menus, and routes UI2 messages. The configuration calls `setup()` at startup. It owns the UI2 surfaces it attaches. [Startup settings](../../lua/config/lib/cmdline.lua)

## Setup

```lua
require('lib.cmdline').setup({
  cmdline = {
    enabled = true,
    view = 'cmdline_popup',
    opts = {
      width = { value = '60%', min = 40, max = 100 },
      border = 'rounded',
      presets = {
        cmdline_popup = { position = 'top', title = 'Command' },
        mini = { position = 'mini', border = 'none' },
      },
    },
    format = {
      cmdline = { pattern = '^:', view = 'cmdline_popup' },
      lua = { pattern = { '^:%s*lua%s+', '^:%s*=%s*' }, view = 'cmdline_popup' },
    },
  },
  messages = { enabled = true, view = 'notify' },
  popupmenu = { enabled = true, backend = 'nui' },
})
```

The public API is `setup(opts)`, `disable()`, and `close_history()`. Configuration has three independent sections: `cmdline` for rendering and format selection, `messages` for message routing and search counts, and `popupmenu` for completion display. Formats select named presets by `view`; the preset controls placement (`top`, `middle`, `bottom`, `mini`, or `custom`), width, border, title, and icon. The local setup also formats `:!` as a filter and Lua commands separately.

Custom extensions can classify commands or `input()` prompts before built-in rules. Return a context name and add a matching `format` and preset. The following setup registers a `Git` command format.

```lua
require('lib.cmdline').setup({ cmdline = {
  extensions = {
    function(state)
      if state.firstc == ':' and (state.lines[1] or ''):match('^Git%s') then
        return 'git'
      end
    end,
  },
  format = { git = { view = 'git', icon = '󰊢' } },
  opts = { presets = { git = { position = 'top', title = 'Git' } } },
} })
```

## Limits and ownership

Requires Neovim 0.13 or newer and a UI supporting floating windows. UI2 is experimental. Load this module during startup to catch early messages. It attaches `ext_cmdline`, `ext_popupmenu`, and `ext_messages` through `vim.ui_attach()`; do not enable a second UI2 implementation alongside it. When Blink or nvim-cmp owns command-line completion, configure the popup backend accordingly to avoid a duplicate menu. Ordinary message routing uses `vim.notify()`; provider behavior affects how notification updates appear.

## Sources

- [Public module](../../lua/lib/cmdline/init.lua), [configuration schema and defaults](../../lua/lib/cmdline/config.lua)
- [Local setup](../../lua/config/lib/cmdline.lua), [theme integration](../../lua/theme/plugins/init.lua)
- Upstream reference: [cmdline.nvim README](https://github.com/aevre/cmdline.nvim/blob/main/README.md)
