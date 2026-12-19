---@class lib.task.Context
---@field cwd string Project directory captured before opening the picker.
---@field bufnr integer Buffer from which the task was requested.
---@field name string Task name.

---@alias lib.task.Command string|string[]
---@alias lib.task.Callback fun(ctx: lib.task.Context)
---@class lib.task.Line
---@field text string
---@field stream 'stdout'|'stderr'

---@class lib.task.Run
---@field id integer
---@field ctx lib.task.Context
---@field job? integer
---@field job_id? integer
---@field lines lib.task.Line[]
---@field pending table<string, string>
---@field status string
---@field action? lib.task.ActionOptions
---@field data? any
---@field changed? fun()
---@field finish? fun(status?: string, lines?: lib.task.Line[])

---@class lib.task.ActionOptions
---@field input? lib.task.Input
---@field output? fun(run: lib.task.Run)

---@alias lib.task.Action fun(cmd: lib.task.Command, ctx: lib.task.Context, run?: lib.task.Run)
---@alias lib.task.Input fun(ctx: lib.task.Context, done: fun(cmd?: lib.task.Command))

---@class lib.task.Spec
---@field action string
---@field cmd lib.task.Command
