# `lib.cmdline`

[English](cmdline.md) | [简体中文](cmdline.zh-CN.md)

[返回库文档](libraries.zh-CN.md)

`lib.cmdline` 渲染 Neovim 命令行输入和补全菜单，并路由 UI2 消息。配置在启动时调用 `setup()`，由模块管理自身挂载的 UI2 界面。[启动配置](../../lua/config/lib/cmdline.lua)

## 配置

```lua
require('lib.cmdline').setup({
  cmdline = {
    enabled = true,
    view = 'cmdline_popup',
    opts = {
      width = { value = '60%', min = 40, max = 100 },
      border = 'rounded',
      presets = {
        cmdline_popup = { position = 'top', title = 'Command' },
        mini = { position = 'mini', border = 'none' },
      },
    },
    format = {
      cmdline = { pattern = '^:', view = 'cmdline_popup' },
      lua = { pattern = { '^:%s*lua%s+', '^:%s*=%s*' }, view = 'cmdline_popup' },
    },
  },
  messages = { enabled = true, view = 'notify' },
  popupmenu = { enabled = true, backend = 'nui' },
})
```

公共 API 为 `setup(opts)`、`disable()` 和 `close_history()`。配置分为三个独立部分：`cmdline` 控制渲染和格式选择，`messages` 控制消息路由和搜索计数，`popupmenu` 控制补全菜单。格式通过 `view` 选择命名预设；预设设置位置（`top`、`middle`、`bottom`、`mini` 或 `custom`）、宽度、边框、标题和图标。本地配置还将 `:!` 识别为 filter，并为 Lua 命令单独选择格式。

自定义扩展可在内置规则之前识别命令或 `input()` 提示。返回 context 名称后，需添加匹配的 `format` 和 preset。下面的配置为 `Git` 命令注册显示格式。

```lua
require('lib.cmdline').setup({ cmdline = {
  extensions = {
    function(state)
      if state.firstc == ':' and (state.lines[1] or ''):match('^Git%s') then
        return 'git'
      end
    end,
  },
  format = { git = { view = 'git', icon = '󰊢' } },
  opts = { presets = { git = { position = 'top', title = 'Git' } } },
} })
```

## 限制与所有权

需要 Neovim 0.13 或更新版本，并需要支持浮动窗口的 UI。UI2 仍属实验性功能。应在启动时加载，以接收早期消息。模块通过 `vim.ui_attach()` 挂载 `ext_cmdline`、`ext_popupmenu` 和 `ext_messages`；不要同时启用另一套 UI2 实现。若 Blink 或 nvim-cmp 负责命令行补全，应相应配置 popup backend，避免重复菜单。普通消息经 `vim.notify()` 路由，通知 provider 会影响更新的显示方式。

## 来源

- [公共模块](../../lua/lib/cmdline/init.lua)、[配置结构和默认值](../../lua/lib/cmdline/config.lua)
- [本地配置](../../lua/config/lib/cmdline.lua)、[主题集成](../../lua/theme/plugins/init.lua)
- 上游参考：[cmdline.nvim README](https://github.com/aevre/cmdline.nvim/blob/main/README.zh-CN.md)
