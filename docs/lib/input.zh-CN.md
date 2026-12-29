# lib.input

[English](input.md) | [简体中文](input.zh-CN.md)

[本地库](libraries.zh-CN.md)

本模块通过 `lib.win` 提供可编辑的浮动输入框。启动时调用 `setup()`，将其安装为 `vim.ui.input` 的实现。原生 `input()` 和 `confirm()` 由 UI2 命令行集成处理。[启动配置](../../lua/config/lib/init.lua) · [lib.cmdline](cmdline.zh-CN.md)

```lua
vim.ui.input({
  prompt = 'Open file',
  scope = 'cursor',
  completion = 'file',
}, function(path)
  if path and path ~= '' then
    vim.cmd.edit(vim.fn.fnameescape(path))
  end
end)
```

`input.input(opts, on_confirm)` 和 `input(opts, on_confirm)` 都能直接打开输入框，返回对应的 `lib.win` 实例。确认时回调收到输入字符串，可以是 `''`。取消时收到 `nil`。打开新输入框会取消上一个。`setup()` 的 `titles` 可以按完整提示文本指定窗口标题；启动配置用它区分符号和文件重命名。

- `default` 设置初始文本，`completion` 接受 `getcompletion()` 支持的类型。插入模式下按 `Tab` 补全，按 `↑` / `↓` 浏览输入历史。
- `scope = 'cursor'` 将窗口放在光标附近，`'line'` 锚定当前行，`'buffer'` 或 `'window'` 锚定当前窗口。其余支持的作用域使用默认编辑器布局。
- `highlight(text)` 返回 `{ start_byte, end_byte, group }` 范围列表，列号以字节计且从零开始。用 `win` 覆盖窗口选项，或用 `expand = false` 固定宽度。
- 补全菜单关闭时按 `Enter` 提交。插入模式按 `Ctrl-C` 或普通模式按 `Esc` / `q` 取消。

`setup({ enabled = false })` 或 `disable()` 关闭接管，`enable()` 重新启用。可用 `:checkhealth lib.input` 查看接管状态。[实现](../../lua/lib/input/init.lua) · [选项](../../lua/lib/input/types.lua)
