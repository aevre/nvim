---@type table<string, lib.task.Action>
local actions = {}

actions.shell = function(cmd, ctx)
  require('lib.task.runner').start(cmd, ctx)
end

actions.edit = function(cmd, ctx)
  if type(cmd) ~= 'string' then
    error('the edit action requires a file path', 0)
  end
  vim.cmd.edit(vim.fn.fnameescape(vim.fs.abspath(cmd, { cwd = ctx.cwd })))
end

actions.lua = function(cmd, ctx)
  if type(cmd) ~= 'string' then
    error('the lua action requires a source string', 0)
  end
  local chunk, err = load(cmd, 'task:' .. ctx.name, 't')
  if not chunk then
    error(err, 0)
  end
  chunk(ctx)
end

return actions
