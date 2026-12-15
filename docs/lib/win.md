# Managed windows

[English](win.md) | [简体中文](win.zh-CN.md)

[Library index](libraries.md)

`lib.win` creates floating windows and splits. Calling the module returns an instance and opens it immediately by default.

```lua
local Win = require('lib.win')
local panel = Win({
  position = 'float', width = 0.8, height = 0.7,
  border = 'rounded', title = 'Preview', text = { 'Hello' },
  keys = { q = 'close', ['<Esc>'] = 'close' },
})
panel:hide() -- close window, keep its scratch buffer
panel:show()
panel:close() -- close and delete its owned scratch buffer
```

`setup()` deep-merges shared defaults. Local defaults in `lua/config/lib/init.lua` enable display, buffer restoration, editor-relative floats, minimal options, centered title/footer and `q = 'close'`. Per-instance values override them. `position` supports `float`, `top`, `right`, `bottom`, `left` and `current`. `show = false` constructs without opening. `hide()` preserves scratch content; `close({ buf = false })` retains it, while caller-supplied buffers are not wiped. Use `destroy()` only when the instance will not be reused. `on_buf`, `on_win` and `on_close` allow lifecycle callbacks.

Public API: [`lua/lib/win/init.lua`](../../lua/lib/win/init.lua). Configuration and defaults: [`lua/lib/win/config.lua`](../../lua/lib/win/config.lua). See [window keymaps](../keymaps.md). Upstream references: [README](https://github.com/aevre/win.nvim/blob/main/README.md), [source](https://github.com/aevre/win.nvim/tree/main/lua/win).
