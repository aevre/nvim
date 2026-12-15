local config = require('lib.task.config')
local actions = require('lib.task.actions')

local M = {}

---@type table<string, lib.task.Callback>
local personal = {}

actions.lib = function(cmd, ctx)
  if type(cmd) ~= 'string' or not personal[cmd] then
    error('the lib action requires the name of a registered personal task', 0)
  end
  personal[cmd](ctx)
end

---@type table<string, lib.task.Input>
local inputs = {
  lua = function(ctx, done)
    require('lib.task.ui').input('Lua source: ', function(source)
      if config.nonblank(source) then
        local chunk, err = load(source, 'task:' .. ctx.name, 't')
        if not chunk then
          vim.notify(tostring(err), vim.log.levels.ERROR)
          return
        end
      end
      done(source)
    end)
  end,
}

--- Register or replace a personal task available in all projects.
---@param name string
---@param callback lib.task.Callback
function M.register(name, callback)
  vim.validate('name', name, config.nonblank, 'nonblank string')
  vim.validate('callback', callback, 'function')
  personal[name] = callback
end

--- Register or replace the handler for a project task action.
---@param name string
---@param handler lib.task.Action
---@param opts? { input?: lib.task.Input }
function M.register_action(name, handler, opts)
  vim.validate('name', name, config.nonblank, 'nonblank string')
  vim.validate('handler', handler, 'function')
  local input = opts and opts.input
  vim.validate('input', input, 'function', true)
  actions[name] = handler
  inputs[name] = input
end

local function collect(done, name)
  local cwd, dir, buf = config.context()
  local tasks = vim.tbl_extend('force', {}, personal)
  local ctx = { cwd = cwd, bufnr = buf }
  if not dir or (name and tasks[name]) then
    done(tasks, ctx)
    return
  end

  local file = vim.fs.joinpath(dir, 'tasks.json')
  require('lib.task.trust').open(file, function(contents)
    local ok, commands = pcall(config.parse, contents)
    if not ok then
      vim.notify(file .. ': ' .. tostring(commands), vim.log.levels.ERROR)
      return
    end
    for task_name, spec in pairs(commands) do
      if not tasks[task_name] then
        tasks[task_name] = function(task_ctx)
          local handler = actions[spec.action]
          if not handler then
            error('unknown action: ' .. spec.action, 0)
          end
          handler(vim.deepcopy(spec.cmd), task_ctx)
        end
      end
    end
    done(tasks, ctx)
  end)
end

---@param tasks table<string, lib.task.Callback>
---@param ctx { cwd: string, bufnr: integer }
---@param name string
local function run(tasks, ctx, name)
  if not tasks[name] then
    vim.notify('Unknown task: ' .. name, vim.log.levels.WARN)
    return
  end
  vim.notify(('Running task %q'):format(name), vim.log.levels.INFO)
  local ok, err =
    pcall(tasks[name], { cwd = ctx.cwd, bufnr = ctx.bufnr, name = name })
  if not ok then
    vim.notify(
      ('Task %q: %s'):format(name, tostring(err)),
      vim.log.levels.ERROR
    )
  end
end

--- Run a task by name.
---@param name string
function M.run(name)
  collect(function(tasks, ctx)
    run(tasks, ctx, name)
  end, name)
end

--- Select a task in the current project.
function M.select()
  collect(function(tasks, ctx)
    local names = vim.tbl_keys(tasks)
    if #names == 0 then
      vim.notify('No tasks available', vim.log.levels.INFO)
      return
    end
    table.sort(names)
    vim.ui.select(names, { prompt = 'Tasks:', kind = 'task' }, function(name)
      if name then
        run(tasks, ctx, name)
      end
    end)
  end)
end

--- Include a Neovim job started by an action in TaskStop.
---@param ctx lib.task.Context
---@param id integer
function M.track_job(ctx, id)
  require('lib.task.jobs').track(ctx, id)
end

--- Stop a named task in the current project, or pick an active job.
---@param name? string
---@return boolean? stopped Whether a named stop request was accepted.
function M.stop(name)
  local jobs = require('lib.task.jobs')
  local active = jobs.list()
  if name then
    local cwd = config.context()
    local channel = vim.bo.channel
    for _, job in ipairs(active) do
      if job.id == channel then
        cwd = job.cwd
        break
      end
    end
    local stopped = false
    for _, job in ipairs(active) do
      if job.name == name and job.cwd == cwd then
        stopped = jobs.stop(job.id) or stopped
      end
    end
    if not stopped then
      vim.notify('No running task named ' .. name, vim.log.levels.WARN)
    end
    return stopped
  end
  if #active == 0 then
    vim.notify('No running tasks')
    return
  end
  vim.ui.select(active, {
    prompt = 'Stop task:',
    kind = 'task_stop',
    format_item = function(job)
      return job.name .. ' — ' .. job.cwd
    end,
  }, function(job)
    if job and not jobs.stop(job.id) then
      vim.notify('Task is no longer running: ' .. job.name)
    end
  end)
end

--- Select a background task run and open its output.
function M.output()
  require('lib.task.output').select()
end

--- Create a project task using the registered action's input flow.
function M.create()
  require('lib.task.create').open(actions, inputs)
end

function M.setup()
  vim.api.nvim_create_user_command('Task', function(opts)
    if opts.args == '' then
      M.select()
    else
      M.run(opts.args)
    end
  end, { nargs = '?', desc = 'Select or run a project task' })
  vim.api.nvim_create_user_command('TaskStop', function(opts)
    M.stop(opts.args ~= '' and opts.args or nil)
  end, { nargs = '?', desc = 'Stop a running task' })
  vim.api.nvim_create_user_command('TaskTrust', function()
    local _, dir = config.context()
    if not dir then
      vim.notify('No .nvim/tasks.json found', vim.log.levels.WARN)
      return
    end
    require('lib.task.trust').open(
      vim.fs.joinpath(dir, 'tasks.json'),
      nil,
      true
    )
  end, { desc = 'Review and trust the project task file' })
  vim.api.nvim_create_user_command('TaskCreate', M.create, {
    desc = 'Create a project task',
  })
  vim.api.nvim_create_user_command('TaskOutput', M.output, {
    desc = 'Select a background task to view its output',
  })
end

return M
