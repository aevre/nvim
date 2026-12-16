local M = {}

---@class lib.task.Job
---@field id integer
---@field job_id integer
---@field name string
---@field cwd string
---@field ctx lib.task.Context

---@type table<string, lib.task.Job>
local jobs = {}

---@type lib.task.Job[]
local history = {}

function M.history()
  return vim.list_slice(history)
end

---@param ctx lib.task.Context
---@param id integer
function M.track(ctx, id)
  local job = {
    id = id,
    job_id = id,
    name = ctx.name,
    cwd = ctx.cwd,
    ctx = ctx,
    terminal_count = ctx.terminal_count,
  }
  if id > 0 then
    jobs[vim.inspect({ id, ctx.cwd, ctx.name })] = job
  end
  table.insert(history, 1, job)
end

---@return lib.task.Job[]
function M.list()
  local active = {}
  for key, job in pairs(jobs) do
    if vim.fn.jobwait({ job.id }, 0)[1] == -1 then
      active[#active + 1] = job
    else
      jobs[key] = nil
    end
  end
  return active
end

---@param matches fun(ctx: lib.task.Context): boolean
function M.clear(matches)
  local active = {}
  for _, job in ipairs(M.list()) do
    active[job] = true
  end
  history = vim.tbl_filter(function(job)
    return active[job] == true or not matches(job.ctx)
  end, history)
end

---@param id integer
---@return boolean
function M.stop(id)
  local ok, result = pcall(vim.fn.jobstop, id)
  return ok and result == 1
end

return M
