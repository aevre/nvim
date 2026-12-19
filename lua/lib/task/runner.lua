local M = {}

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

---@param ctx lib.task.Context
---@param buf integer
function M.start_terminal(ctx, buf)
  local channel = vim.bo[buf].channel
  local run = {
    id = next_id,
    ctx = ctx,
    job = channel,
    job_id = channel,
    lines = {},
    pending = {},
    status = 'Running',
  }
  next_id = next_id + 1
  table.insert(runs, 1, run)
  require('lib.task.jobs').track(ctx, channel)

  local function finish()
    if run.status ~= 'Running' then
      return
    end
    if vim.api.nvim_buf_is_valid(buf) then
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      local first = math.max(1, #lines - max_lines + 1)
      for i = first, #lines do
        run.lines[#run.lines + 1] =
          { text = lines[i]:sub(1, max_line_bytes), stream = 'stdout' }
      end
    end
    local code = vim.v.event.status or 0
    run.status = ('Exited (%d)'):format(code)
    run.job = nil
    changed(run)
  end
  vim.api.nvim_create_autocmd('TermClose', {
    buffer = buf,
    once = true,
    callback = finish,
  })
  return run
end

---@param ctx lib.task.Context
---@param options lib.task.ActionOptions
function M.start_action(ctx, options)
  local run = {
    id = next_id,
    ctx = ctx,
    lines = {},
    pending = {},
    status = 'Running',
    action = options,
  }
  next_id = next_id + 1
  table.insert(runs, 1, run)
  function run.finish(status, lines)
    run.status = status or 'Exited'
    run.lines = lines or run.lines
    changed(run)
  end
  return run
end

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
