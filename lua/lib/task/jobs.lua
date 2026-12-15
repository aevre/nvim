local M = {}

---@class lib.task.Job
---@field id integer
---@field name string
---@field cwd string

---@type table<string, lib.task.Job>
local jobs = {}

---@param ctx lib.task.Context
---@param id integer
function M.track(ctx, id)
  if id > 0 then
    jobs[vim.inspect({ id, ctx.cwd, ctx.name })] =
      { id = id, name = ctx.name, cwd = ctx.cwd }
  end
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
