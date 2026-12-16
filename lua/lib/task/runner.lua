local M = {}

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
---@field changed? fun()

---@type lib.task.Run[]
local runs = {}
local next_id = 1
local max_lines = 1000
local max_line_bytes = 4096

function M.list()
  return vim.list_slice(runs)
end

---@param matches fun(ctx: lib.task.Context): boolean
function M.clear(matches)
  runs = vim.tbl_filter(function(run)
    return run.status == 'Running' or not matches(run.ctx)
  end, runs)
end

---@param run lib.task.Run
local function changed(run)
  if run.changed then
    run.changed()
  end
end

---@param run lib.task.Run
---@param stream 'stdout'|'stderr'
---@param data string[]
local function receive(run, stream, data)
  local first = (run.pending[stream] or '') .. data[1]
  local lines = run.lines
  if #data == 1 then
    if data[1] == '' then -- EOF
      if first ~= '' then
        lines[#lines + 1] = { text = first, stream = stream }
      end
      run.pending[stream] = nil
    else
      run.pending[stream] = first:sub(1, max_line_bytes)
    end
  else
    lines[#lines + 1] = { text = first:sub(1, max_line_bytes), stream = stream }
    for i = math.max(2, #data - max_lines), #data - 1 do
      lines[#lines + 1] =
        { text = data[i]:sub(1, max_line_bytes), stream = stream }
    end
    run.pending[stream] = data[#data]:sub(1, max_line_bytes)
  end
  if #lines > max_lines then
    run.lines = vim.list_slice(lines, #lines - max_lines + 1)
  end
  changed(run)
end

---@param cmd lib.task.Command
---@param ctx lib.task.Context
function M.start(cmd, ctx)
  ---@type lib.task.Run
  local run = {
    id = next_id,
    ctx = ctx,
    lines = {},
    pending = {},
    status = 'Running',
  }
  next_id = next_id + 1
  table.insert(runs, 1, run)
  local ok, job = pcall(vim.fn.jobstart, cmd, {
    cwd = ctx.cwd,
    stdin = 'null',
    on_stdout = function(_, data)
      receive(run, 'stdout', data)
    end,
    on_stderr = function(_, data)
      receive(run, 'stderr', data)
    end,
    on_exit = function(_, code)
      run.job = nil
      run.status = ('Exited (%d)'):format(code)
      changed(run)
    end,
  })
  if not ok or job <= 0 then
    run.status = 'Failed to start'
    local message = ok and ('jobstart returned %d'):format(job) or tostring(job)
    for _, line in ipairs(vim.split(message, '\n', { plain = true })) do
      run.lines[#run.lines + 1] = { text = line, stream = 'stderr' }
    end
    error(message, 0)
  end
  run.job = job
  run.job_id = job
  require('lib.task.jobs').track(ctx, job)
end

return M
