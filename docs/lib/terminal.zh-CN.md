# `lib.terminal`

[English](terminal.md) | [简体中文](terminal.zh-CN.md)

[返回库文档](libraries.zh-CN.md)

`lib.terminal` 在 Neovim 终端中运行命令，并按需复用浮窗或分屏。配置位于 [lua/config/lib/init.lua](../../lua/config/lib/init.lua)，调用方包括 [终端快捷键](../../lua/config/keymaps/terminal.lua)、[项目任务](../../lua/config/lib/task.lua) 和 LazyGit。

## 配置与使用

```lua
require('lib.terminal').setup({
  win = { style = 'terminal' },
})

local terminal = require('lib.terminal')
terminal.toggle({ 'git', 'status' }, { cwd = vim.fn.getcwd() })
terminal.open('make test', { win = { position = 'bottom' }, count = 1 })
terminal.select()
```

命令可以是 shell 字符串或 argv 数组。需要避免 shell 解析参数时使用数组。`setup()` 设置默认值，单次调用选项会覆盖默认值。

## API

- `open(cmd?, opts?)` 始终新建终端。
- `get(cmd?, opts?)` 返回匹配终端和 `created` 标记。设置 `create = false` 可仅查询。
- `toggle(cmd?, opts?)` 隐藏或打开匹配终端。
- `focus(cmd?, opts?)` 聚焦匹配终端；已聚焦时隐藏。
- `list()` 返回有效终端；`select()` 通过 `vim.ui.select()` 选择。
- `tid(cmd?, opts?)` 计算复用 ID。复用依据命令、cwd、环境变量和 count。
- `parse(command)` 解析 shell 命令；`colorize()` 为终端输出应用高亮。

常用选项包括 `win`、`cwd`、`env`、`count`、`shell`、`interactive`、`start_insert`、`auto_insert` 和 `auto_close`。`interactive` 默认为 true，并控制进入插入模式及成功退出后关闭的行为。终端窗口样式和按键来自 `lib.win` 的 `terminal` style。本配置用 `jk` 退出终端模式，用 `q` 隐藏窗口。

## 限制

`open()` 不会复用终端。需要复用时使用 `toggle()` 或 `get()`。复用标识包含 cwd、环境变量和 count，其中任何一项变化都会对应另一个终端。终端窗口依赖配置中的 `lib.win` 集成。

## 来源

- [实现](../../lua/lib/terminal/init.lua)、[类型](../../lua/lib/terminal/types.lua)
- [配置](../../lua/config/lib/init.lua)、[快捷键](../../lua/config/keymaps/terminal.lua)、[任务调用方](../../lua/config/lib/task.lua)
- 上游参考：[terminal.nvim README](https://github.com/aevre/terminal.nvim/blob/main/README.zh-CN.md)
