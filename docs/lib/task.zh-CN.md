# 项目任务

[English](task.md) | [简体中文](task.zh-CN.md)

[本地库](libraries.zh-CN.md) · [配置说明](../configuration.zh-CN.md)

## 快速开始

在项目根目录创建 `.nvim/tasks.json`。对象的键就是 `:Task` 中显示的任务名。

```json
{
  "构建": "pnpm build",
  "测试": ["pnpm", "test"],
  "开发服务": { "action": "terminal", "cmd": ["pnpm", "dev"] },
  "显示项目目录": { "action": "lua", "cmd": "local ctx = ...; vim.notify(ctx.cwd)" }
}
```

运行 `:Task` 时，如果当前项目的 `.nvim/tasks.json` 尚未信任，会自动打开只读预览。审核后按 `t` 信任这份内容并继续，按 `q` 取消本次操作。也可以用 `:TaskTrust` 单独打开预览，不运行任务。文件内容变更后需要重新审核。配置从当前文件所在目录向上查找，未命名及特殊缓冲区从当前工作目录开始查找。`ctx.cwd` 是包含 `.nvim/tasks.json` 的项目目录。

- `:Task` 打开任务选择器，`:Task 构建` 直接运行指定任务。
- `:TaskCreate` 依次询问任务名、action 和参数，然后写入检测到的项目中的 `.nvim/tasks.json`，文件不存在时会新建。已有同名任务或配置中有未保存的修改时会拒绝写入。可以用 `:TaskTrust` 审核更新后的 JSON，也可以在下次运行 `:Task` 时审核。
- `:TaskStop` 列出正在运行且已登记的任务供选择。`:TaskStop 构建` 或 `require('lib.task').stop('构建')` 中断当前项目的指定任务，已有输出仍可查看。
- 每次 `:Task` / `task.run()` 都启动一次新的运行并保留独立输出；同名任务可并行运行。`:TaskRerun`（`<leader>tr`）列出当前项目的每次历史运行，包括 `shell` 和登记了 job 的 `terminal` 等动作。重跑只针对所选的那次运行：若它仍在运行，先中断并等待退出；结束后再启动新运行。重跑使用当前任务定义并检查信任。在输出窗口按 `r` 重跑当前显示的这次运行。
- `:TaskOutput` 列出每次后台运行（同一任务的多次运行分别显示），选择一项即可查看实时标准输出、标准错误和退出码。警告和错误输出使用当前主题的诊断颜色。按 `x` 停止当前显示的运行并保留日志窗口，按 `q` 关闭窗口时后台任务会继续运行。全局快捷键为 `<leader>tt` 选择运行、`<leader>tc` 创建、`<leader>to` 查看输出、`<leader>tx` 选择要停止的运行。

- `:TaskClear 构建` 从 `:TaskOutput` 和 `:TaskRerun` 中清除当前项目已结束的「构建」记录。`:TaskClearAll` 清除当前项目所有已结束的记录。正在运行的任务仍可查看。Lua 中可调用 `require('lib.task').clear('构建')`，省略任务名则清理当前项目的全部已结束记录。

| Action | 行为 |
| --- | --- |
| `shell`（默认） | 在后台运行命令，无需打开窗口。 |
| `lua` | 在当前 Neovim 中执行 Lua 源码，任务上下文通过 `...` 传入。信任文件前请一并审核 Lua 代码。 |

| `lib` | 按名称调用个人配置中通过 `task.register()` 注册的回调。例如 `{ "action": "lib", "cmd": "显示缓冲区" }`。 |
| `edit` | 打开文件。`cmd` 是路径，相对路径以项目根目录为基准。 |

本配置通过 `register_action()` 加载以下扩展。已有的 `"action": "terminal"` 配置可以继续使用。[扩展注册](../../lua/config/lib/task.lua)

| Action | 行为 |
| --- | --- |
| `terminal` | 启动交互终端，命令退出后保留输出。每次正常 `:Task` 运行都会使用新的终端。 |
| `lazygit` | 在项目目录打开 Lazygit，`cmd` 接收参数数组，例如 `["log"]`。`:TaskCreate` 可选择打开 `status` 或 `log`。需要安装 `lazygit`。 |

对于 `shell` 和 `terminal`，字符串使用 Neovim 配置的 shell，数组直接传递程序名与参数。后台日志在当前会话内保留每次运行，最多 1,000 行，每行最多 4,096 字节。

## Lua API

`register_action(name, handler)` 为 JSON 的 `action` 字段注册处理器。处理器接收 `cmd`（字符串或字符串数组）和 `ctx`（含 `name`、`cwd`、`bufnr`）。`register(name, callback)` 直接向选择器添加个人任务，回调只接收 `ctx`，同名时个人任务优先。

```lua
local task = require('lib.task')

task.register_action('preview', function(cmd, ctx)
  require('lib.terminal').open(cmd, { cwd = ctx.cwd })
end)

task.register('显示缓冲区', function(ctx)
  vim.notify(vim.api.nvim_buf_get_name(ctx.bufnr))
end)

vim.keymap.set('n', '<leader>rt', task.select, { desc = '选择任务' })
vim.keymap.set('n', '<leader>ro', task.output, { desc = '查看任务输出' })
```

给 `register_action` 传入第三个参数 `{ input = function(ctx, done) ... end }` 可以自定义 `:TaskCreate` 的输入。输入函数支持异步完成，调用 `done(cmd)` 提交命令字符串或参数数组，调用 `done(nil)` 取消。未注册自定义输入时，会提示输入字符串。内置 `lua` 提供源码输入。

```lua
task.register_action('package_script', function(cmd, ctx)
  require('lib.terminal').open(cmd, { cwd = ctx.cwd })
end, {
  input = function(_, done)
    vim.ui.select({ 'dev', 'preview' }, { prompt = '选择脚本' }, function(script)
      done(script and { 'pnpm', 'run', script })
    end)
  end,
})
```

项目配置可以用 `"预览": { "action": "preview", "cmd": ["pnpm", "preview"] }` 调用自定义处理器。使用 `task.run(name)` 可以直接运行任务。`TaskOutput` 跟踪内置 `shell` 动作，其他处理器可自行管理界面和结果。启动 Neovim job 的扩展可以调用 `task.track_job(ctx, job_id)`，让它出现在 `:TaskStop` 中。

## 主题

任务输入框、选择器、输出窗口和任务终端边框使用 `Task*` 高亮组，跟随当前配色和透明模式。[主题配置](../../lua/theme/plugins/task.lua)

## 源码布局

- `lua/lib/task/init.lua` 提供 Lua API 并注册命令。
- `config.lua` 查找、信任并验证项目配置，`types.lua` 定义公共类型。
- `actions.lua` 与 `init.lua` 定义内置处理器，`create.lua` 负责交互创建和写入 JSON。
- 配置入口管理初始化顺序，任务扩展单独注册。[启动入口](../../lua/config/lib/init.lua) · [任务扩展](../../lua/config/lib/task.lua)
- `runner.lua` 管理后台进程与输出，`output.lua` 提供运行记录选择器和实时日志窗口。
