# 托管窗口

[English](win.md) | [简体中文](win.zh-CN.md)

[库索引](libraries.zh-CN.md)

`lib.win` 用于创建浮动窗口和分屏。直接调用模块会返回实例，并默认立即打开窗口。

```lua
local Win = require('lib.win')
local panel = Win({
  position = 'float', width = 0.8, height = 0.7,
  border = 'rounded', title = '预览', text = { '你好' },
  keys = { q = 'close', ['<Esc>'] = 'close' },
})
panel:hide() -- 关闭窗口并保留 scratch buffer
panel:show()
panel:close() -- 关闭并删除实例拥有的 scratch buffer
```

`setup()` 深度合并共享默认配置。本地 `lua/config/lib/init.lua` 默认启用显示、buffer 恢复、相对编辑器的浮窗、minimal 选项、居中标题/footer 和 `q = 'close'`。实例配置优先。`position` 支持 `float`、`top`、`right`、`bottom`、`left` 和 `current`。`show = false` 可先构造而不打开。`hide()` 保留 scratch 内容；`close({ buf = false })` 也保留它，用户传入的 buffer 不会被删除。实例不再复用时才调用 `destroy()`。`on_buf`、`on_win`、`on_close` 可处理生命周期事件。

公共 API：[`lua/lib/win/init.lua`](../../lua/lib/win/init.lua)。配置和默认值：[`lua/lib/win/config.lua`](../../lua/lib/win/config.lua)。另见[窗口快捷键](../keymaps.zh-CN.md)。上游参考：[README](https://github.com/aevre/win.nvim/blob/main/README.zh-CN.md)，[源码](https://github.com/aevre/win.nvim/tree/main/lua/win)。
