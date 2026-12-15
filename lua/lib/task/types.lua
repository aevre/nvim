---@class lib.task.Context
---@field cwd string Project directory captured before opening the picker.
---@field bufnr integer Buffer from which the task was requested.
---@field name string Task name.

---@alias lib.task.Command string|string[]
---@alias lib.task.Callback fun(ctx: lib.task.Context)
---@alias lib.task.Action fun(cmd: lib.task.Command, ctx: lib.task.Context)
---@alias lib.task.Input fun(ctx: lib.task.Context, done: fun(cmd?: lib.task.Command))

---@class lib.task.Spec
---@field action string
---@field cmd lib.task.Command
