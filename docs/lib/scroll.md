# Smooth scrolling

[English](scroll.md) | [简体中文](scroll.zh-CN.md)

[Library index](libraries.md)

`lib.scroll` animates larger vertical or horizontal view changes while preserving normal cursor and view state. `lua/config/lib/init.lua` enables it at startup.

```lua
local scroll = require('lib.scroll')
scroll.setup({
  enabled = true,
  animate = { duration = { step = 10, total = 200 }, easing = 'linear' },
  animate_repeat = {
    delay = 100,
    duration = { step = 5, total = 50 },
    easing = 'linear',
  },
})
-- Later, if needed
scroll.disable()
scroll.enable()
```

Defaults skip terminal buffers. `filter(buf)` must return true to animate. The local filter also checks `vim.g.core_scroll` and `vim.b[buf].core_scroll`; either can disable scrolling with `false`. Scrolling also respects `core_animate` and `core_animate_scroll`. Ordinary and repeated scrolls use separate animation settings, with repeats detected inside `delay`. Setup enables the integration unless `enabled = false`; `disable()` removes its autocmds and tracking, and `enable()` reinstalls them. Paste mode and macro recording/execution are skipped.

Implementation: [`lua/lib/scroll/init.lua`](../../lua/lib/scroll/init.lua), defaults: [`lua/lib/scroll/config.lua`](../../lua/lib/scroll/config.lua). Upstream reference: [README](https://github.com/aevre/scroll.nvim/blob/main/README.md) and [source](https://github.com/aevre/scroll.nvim/tree/main/lua/scroll).
