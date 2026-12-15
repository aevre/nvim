# 动画

[English](animate.md) | [简体中文](animate.zh-CN.md)

[库索引](libraries.zh-CN.md)

`lib.animate` 用于数值插值，也被 `lib.scroll` 和 `lib.notify` 使用。

```lua
local animate = require('lib.animate')
animate.setup({ duration = 20, easing = 'linear', fps = 120 })
local handle = animate(0, 100, function(value, ctx)
  print(value, ctx.done)
end, { id = 'demo', int = true })
-- handle:stop() 取消动画，animate.del('demo') 按 ID 取消
```

`duration` 是每单位毫秒数，也可以是 `{ step = n, total = n }`。`easing` 接受内置名称或函数。单次动画选项覆盖 setup 默认值。复用 `id` 会先停止旧动画。结束时回调的 `ctx.done` 为 true。`enabled({ name = 'scroll', buf = bufnr })` 遵循 buffer 或全局的 `core_animate` 与 `core_animate_scroll` 开关。

`lua/config/lib/init.lua` 负责 setup。公共实现见 [`lua/lib/animate/init.lua`](../../lua/lib/animate/init.lua)，默认值见 [`config.lua`](../../lua/lib/animate/config.lua)。上游参考：[README](https://github.com/aevre/animate.nvim/blob/main/README.zh-CN.md) 和 [源码](https://github.com/aevre/animate.nvim/tree/main/lua/animate)。
