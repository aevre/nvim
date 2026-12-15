# `lib.lazygit`

[English](lazygit.md) | [简体中文](lazygit.zh-CN.md)

[返回库文档](libraries.zh-CN.md)

`lib.lazygit` 通过 `lib.terminal` 启动 LazyGit，并生成主题及 Neovim 远程编辑集成配置。模块在 [lua/config/lib/init.lua](../../lua/config/lib/init.lua) 中 setup；[终端快捷键](../../lua/config/keymaps/terminal.lua) 的 `<leader>gg` 调用 `open()`。

## 配置与使用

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

`open()` 也接受 `args`、`cwd` 和终端选项。`log()` 默认打开仓库日志。`log_file()` 使用当前已命名文件及其目录；当前 buffer 未命名时返回 `nil` 并发出警告。模块可直接调用，`lazygit(opts)` 等价于 `open(opts)`。

## 配置

`setup()` 设置默认值，单次调用选项会覆盖默认值。`configure` 默认为 true。本地默认值启用 Neovim 远程编辑、Nerd Font v3，并将生成主题写入 Neovim cache 目录。`config` 添加 LazyGit 配置值；`theme` 将 LazyGit 主题字段映射到 Neovim 高亮组或颜色；`theme_path` 指定生成主题文件的位置。

启用配置时，集成会在 `ColorScheme` 和 `ThemeApply` 事件后更新主题，通过 `LG_CONFIG_FILE` 保留已有 LazyGit 配置，并加入生成的主题。设置 `configure = false` 可跳过这些集成配置。

## 限制

系统必须安装外部 `lazygit` 命令，且它位于 `$PATH` 中。`log_file()` 需要当前 buffer 有文件名。每次调用都会通过 `lib.terminal` 新开一个终端。

## 来源

- [实现](../../lua/lib/lazygit/init.lua)、[默认配置](../../lua/lib/lazygit/config.lua)
- [配置](../../lua/config/lib/init.lua)、[快捷键](../../lua/config/keymaps/terminal.lua)
- 上游参考：[lazygit.nvim README](https://github.com/aevre/lazygit.nvim/blob/main/README.zh-CN.md)
