# Animation

[English](animate.md) | [简体中文](animate.zh-CN.md)

[Library index](libraries.md)

`lib.animate` interpolates numbers and is also used by `lib.scroll` and `lib.notify`.

```lua
local animate = require('lib.animate')
animate.setup({ duration = 20, easing = 'linear', fps = 120 })
local handle = animate(0, 100, function(value, ctx)
  print(value, ctx.done)
end, { id = 'demo', int = true })
-- handle:stop() cancels; animate.del('demo') cancels by ID
```

`duration` is milliseconds per unit or `{ step = n, total = n }`. `easing` accepts a built-in name or a function. Per-animation options override setup defaults. Reusing an `id` stops its previous animation. The final callback has `ctx.done = true`. `enabled({ name = 'scroll', buf = bufnr })` honors `core_animate` and `core_animate_scroll` buffer/global switches.

Setup is called from `lua/config/lib/init.lua`. Public implementation is in [`lua/lib/animate/init.lua`](../../lua/lib/animate/init.lua), with defaults in [`config.lua`](../../lua/lib/animate/config.lua). Upstream reference: [README](https://github.com/aevre/animate.nvim/blob/main/README.md) and [source](https://github.com/aevre/animate.nvim/tree/main/lua/animate).
