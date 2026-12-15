# lib.notify

[English](notify.md) | [简体中文](notify.zh-CN.md)

[本地库](libraries.zh-CN.md)

启动时，`lib.notify` 接管 `vim.notify` 并启用 LSP 进度显示。常规通知使用堆叠的浮动窗口，并在当前会话保留历史。Fidget 在单独的窗口堆栈显示临时消息和进度，并维护独立历史。按 `<leader>n` 查看常规通知历史，按 `<leader>fn` 查看 Fidget 历史。[启动配置](../../lua/config/lib/notify.lua) · [快捷键](../../lua/plugins/qol/fzf.lua)

## 通知与进度

```lua
local notify = require('lib.notify')

vim.notify('Index updated', vim.log.levels.INFO, { title = 'Workspace' })
local token = notify.fidget.send('Index', 'Scanning', { spinner = true })
-- From later callbacks for the same operation
notify.fidget.update(token, 'Writing index')
notify.fidget.finish(token, 'Index updated')
```

每条通知可通过 `title`、`timeout` 和 `id` 设置标题、显示时间和更新标识。`timeout = false` 会让通知保持显示，直到手动关闭。复用仍活跃的 `id` 会更新通知。`history()` 读取常规历史，`clear_history()` 清空历史，`dismiss({ pending = true })` 同时关闭 Fidget。用 `picker({ kind = 'fidget' })` 查看独立的 Fidget 历史。选择器支持 `fzf`、`telescope` 和 `select` 后端，具体取决于当前环境。

## 路由与配置

`setup(opts)` 接受 `timeout`、`border`、`max_visible`、`animation` 和 `lsp_progress` 等选项。`routes` 按顺序匹配事件，`exact` 和 `prefix` 匹配标签，`message` 接受 Vim 正则表达式。例如，启动配置将保存确认消息发往 `fidget`，其余 `notify` 和 `msg.show.*` 事件发往常规通知后端。[启动配置](../../lua/config/lib/notify.lua)

`emit(tag, level, content, data, meta)` 发布事件。`subscribe(id, match, min_level, handler[, backend])` 注册监听器并返回取消订阅函数。具名后端接收路由选中的事件。`restore()` 恢复原来的 `vim.notify` 并拆除本次配置启用的 LSP 进度集成。可用 `:checkhealth lib.notify` 查看安装状态。[API](../../lua/lib/notify/init.lua) · [选项](../../lua/lib/notify/config.lua) · [lib.cmdline](cmdline.zh-CN.md)
