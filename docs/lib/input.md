# lib.input

[English](input.md) | [简体中文](input.zh-CN.md)

[Local Libraries](libraries.md)

This module uses `lib.win` to present an editable prompt buffer. Startup calls `setup()` to install it as `vim.ui.input`. Native `input()` and `confirm()` go through the UI2 command-line integration. [Startup settings](../../lua/config/lib/init.lua) · [lib.cmdline](cmdline.md)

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

`input.input(opts, on_confirm)` or `input(opts, on_confirm)` opens a prompt directly and returns its `lib.win` instance. The callback receives the submitted string, including `''`, or `nil` on cancellation. Opening another prompt cancels the previous one. Use `titles` in `setup()` to set window titles by exact prompt text. Startup uses it for symbol and file rename prompts.

- `default` sets the initial text. `completion` accepts a type supported by `getcompletion()`. Use `Tab` in Insert mode for completion and `↑` / `↓` for input history.
- `scope = 'cursor'` anchors near the cursor, `'line'` anchors to the current line, and `'buffer'` or `'window'` anchors to the current window. Other supported scope names use the default editor layout.
- `highlight(text)` returns `{ start_byte, end_byte, group }` ranges with zero-based byte columns. Use `win` for window overrides or `expand = false` for fixed width.
- `Enter` submits when the completion menu is closed. Use `Ctrl-C` in Insert mode or `Esc` / `q` in Normal mode to cancel.

`setup({ enabled = false })` or `disable()` disables the override. `enable()` installs it again. `:checkhealth lib.input` reports whether the override is active. [Implementation](../../lua/lib/input/init.lua) · [Options](../../lua/lib/input/types.lua)
