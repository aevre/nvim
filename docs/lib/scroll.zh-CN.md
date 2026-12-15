# 平滑滚动

[English](scroll.md) | [简体中文](scroll.zh-CN.md)

[库索引](libraries.zh-CN.md)

`lib.scroll` 会为较大的垂直或水平视图变化添加动画，同时保留正常的光标和视图状态。`lua/config/lib/init.lua` 在启动时启用它。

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
-- 需要时可稍后调用
scroll.disable()
scroll.enable()
```

默认跳过 terminal buffer。`filter(buf)` 返回 true 才执行动画。本地过滤器还会检查 `vim.g.core_scroll` 和 `vim.b[buf].core_scroll`，设为 `false` 即可关闭滚动动画。滚动也遵循 `core_animate` 和 `core_animate_scroll`。普通滚动与连续重复滚动使用不同配置，重复判定时间由 `delay` 控制。调用 setup 时默认启用，除非 `enabled = false`。`disable()` 会移除 autocmd 并清理跟踪状态，`enable()` 会重新安装。粘贴模式及宏录制或执行期间会跳过动画。

实现见 [`lua/lib/scroll/init.lua`](../../lua/lib/scroll/init.lua)，默认值见 [`lua/lib/scroll/config.lua`](../../lua/lib/scroll/config.lua)。上游参考：[README](https://github.com/aevre/scroll.nvim/blob/main/README.zh-CN.md) 和 [源码](https://github.com/aevre/scroll.nvim/tree/main/lua/scroll)。
