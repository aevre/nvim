---@class lib.terminal.Configuration
local M = {}

---@type lib.terminal.Config
local defaults = {
  win = {
    style = 'terminal',
    wo = {
      winhighlight = 'Normal:NormalFloat,NormalNC:NormalFloat,FloatBorder:FloatBorder,FloatTitle:FloatTitle',
    },
    backdrop = false,
  },
}

---@type lib.terminal.Config
local config = {}

---@param opts? lib.terminal.Config
---@return lib.terminal.Config
function M.setup(opts)
  config = vim.tbl_deep_extend('force', config, vim.deepcopy(opts or {}))
  return M.get()
end

---@param opts? lib.terminal.Opts
---@return lib.terminal.Opts
function M.get(opts)
  local ret = vim.tbl_deep_extend(
    'force',
    vim.deepcopy(defaults),
    vim.deepcopy(config),
    vim.deepcopy(opts or {})
  )
  ---@cast ret lib.terminal.Opts
  return ret
end

return M
