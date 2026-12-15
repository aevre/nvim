# Project Tasks

[English](task.md) | [简体中文](task.zh-CN.md)

[Local Libraries](libraries.md) · [Configuration](../configuration.md)

## Quick start

Create `.nvim/tasks.json` in the project root. The object keys are the task names shown by `:Task`.

```json
{
  "Build": "pnpm build",
  "Test": ["pnpm", "test"],
  "Dev server": { "action": "terminal", "cmd": ["pnpm", "dev"] },
  "Show project root": { "action": "lua", "cmd": "local ctx = ...; vim.notify(ctx.cwd)" }
}
```

When `:Task` finds an untrusted `.nvim/tasks.json`, it opens a read-only preview. Press `t` to trust the reviewed content and continue, or `q` to cancel. Use `:TaskTrust` to open the preview without running a task. Changes require another review. The runner searches upward from the current file's directory, or from the current working directory in unnamed and special buffers. `ctx.cwd` is the project directory containing `.nvim/tasks.json`.

- `:Task` opens the task picker. `:Task Build` runs `Build` directly.
- `:TaskCreate` asks for a task name, an action, and its input. It writes `.nvim/tasks.json` in the detected project, creating the file if needed. Existing task names and unsaved edits are protected. Review the updated JSON with `:TaskTrust`, or review it when prompted by `:Task`.
- `:TaskStop` opens a picker of running tracked jobs. `:TaskStop Build` or `require('lib.task').stop('Build')` stops a named task in the current project. Existing output stays available.
- `:TaskRerun` (`<leader>tr`) lists tasks previously run in the current project, including `shell` and `terminal` tasks. Selecting a running task stops it and waits for it to exit before starting it again. Finished tasks restart directly. Press `r` in the output window to restart the displayed task and follow its new output. Reruns use the current task definition and check trust before stopping a running job.
- `:TaskOutput` lists background runs with their status. Choose a run to see live stdout and stderr and the exit code. Warning lines and error output use the active theme’s diagnostic colors. Press `x` to stop the displayed run and keep its log open. Press `q` to close the view while the process continues. The global mappings are `<leader>tt` to run, `<leader>tc` to create, `<leader>to` to view output, and `<leader>tx` to pick a task to stop.

| Action | Behavior |
| --- | --- |
| `shell` (default) | Starts a background job without opening a window. |
| `lua` | Runs a Lua source string inside the current Neovim instance. The task context is passed as `...`. Review it as executable code before trusting the file. |

| `lib` | Calls a personal callback by its `task.register()` name. For example, `{ "action": "lib", "cmd": "Show buffer" }`. |
| `edit` | Opens a file. Relative paths resolve from the project root. |

This configuration installs the following extensions through `register_action()`. Existing tasks using `"action": "terminal"` still work. [Extension registration](../../lua/config/lib/task.lua)

| Action | Behavior |
| --- | --- |
| `terminal` | Opens an interactive terminal and keeps its output after exit. Running terminals for the same command and directory are reused. |
| `lazygit` | Opens Lazygit at the project root. Pass arguments as an array such as `["log"]`. `:TaskCreate` offers `status` or `log`. Requires the `lazygit` executable. |

For `shell` and `terminal`, a string uses Neovim's configured shell. An array passes the executable and arguments directly. Background logs keep the latest 1,000 lines, capped at 4,096 bytes each, for the latest run of each task per project in the current session. Running the same background task again while it is active keeps the existing process.

## Lua API

`register_action(name, handler)` registers a handler for the JSON `action` field. It receives `cmd` as a string or a string array and `ctx` with `name`, `cwd`, and `bufnr`. `register(name, callback)` adds a personal task directly to the picker. It receives only `ctx` and takes precedence over a project task with the same name.

```lua
local task = require('lib.task')

task.register_action('preview', function(cmd, ctx)
  require('lib.terminal').open(cmd, { cwd = ctx.cwd })
end)

task.register('Show buffer', function(ctx)
  vim.notify(vim.api.nvim_buf_get_name(ctx.bufnr))
end)

vim.keymap.set('n', '<leader>rt', task.select, { desc = 'Select task' })
vim.keymap.set('n', '<leader>ro', task.output, { desc = 'View task output' })
```

Pass `{ input = function(ctx, done) ... end }` as the third argument to `register_action` to customize `:TaskCreate`. Call `done(cmd)` with a command string or argument array, or `done(nil)` to cancel. The callback can finish asynchronously. Without a custom input, `:TaskCreate` prompts for a string. The built-in `lua` action prompts for source code.

```lua
task.register_action('package_script', function(cmd, ctx)
  require('lib.terminal').open(cmd, { cwd = ctx.cwd })
end, {
  input = function(_, done)
    vim.ui.select({ 'dev', 'preview' }, { prompt = 'Package script' }, function(script)
      done(script and { 'pnpm', 'run', script })
    end)
  end,
})
```

A project can then declare `"Preview": { "action": "preview", "cmd": ["pnpm", "preview"] }`. Use `task.run(name)` to run a task directly. The `TaskOutput` view tracks the built-in `shell` action. Other handlers manage their own UI and results. An extension that starts a Neovim job can call `task.track_job(ctx, job_id)` to expose it in `:TaskStop`.

## Theme

The input prompts, task pickers, output window, and task terminal frames use the `Task*` highlight groups. The adapter follows the active palette and transparency setting. [Theme adapter](../../lua/theme/plugins/task.lua)

## Source layout

- `lua/lib/task/init.lua` exposes the Lua API and registers commands.
- `config.lua` finds and validates project configuration. `trust.lua` handles review and content-based trust. `types.lua` defines the public types.
- `actions.lua` and `init.lua` define the built-in handlers. `create.lua` handles the creation flow and JSON writes.
- The configuration entry point controls setup order. Task extensions are registered separately. [Startup entry point](../../lua/config/lib/init.lua) · [Task extensions](../../lua/config/lib/task.lua)
- `runner.lua` owns background processes and their output. `output.lua` renders the run picker and live log view.
