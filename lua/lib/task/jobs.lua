local M = {}

---@class lib.task.Job
---@field id integer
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
  local job = { id = id, name = ctx.name, cwd = ctx.cwd, ctx = ctx }
  if id > 0 then
    jobs[vim.inspect({ id, ctx.cwd, ctx.name })] = job
  end
  for i, previous in ipairs(history) do
    if previous.cwd == ctx.cwd and previous.name == ctx.name then
      table.remove(history, i)
      break
    end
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

---@param id integer
---@return boolean
function M.stop(id)
  local ok, result = pcall(vim.fn.jobstop, id)
  return ok and result == 1
end

return M
