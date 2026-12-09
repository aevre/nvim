---@class lib.notify.LevelInfo
---@field value? integer
---@field icon? string

---@class lib.notify.LevelEntry
---@field value? integer
---@field icon? string
---@field [string] lib.notify.LevelEntry|fun(level?: lib.notify.Level): string

---@class lib.notify.Levels
---@field TRACE lib.notify.LevelInfo
---@field DEBUG lib.notify.LevelInfo
---@field INFO lib.notify.LevelInfo
---@field WARN lib.notify.LevelInfo
---@field ERROR lib.notify.LevelInfo
---@field none lib.notify.LevelInfo
---@field name fun(level?: lib.notify.Level): string

---@class lib.notify.Levels
local M = {
  TRACE = { value = vim.log.levels.TRACE or 0, icon = '·' },
  DEBUG = { value = vim.log.levels.DEBUG, icon = '󰃤' },
  INFO = { value = vim.log.levels.INFO, icon = '󰋼' },
  WARN = { value = vim.log.levels.WARN, icon = '󰀪' },
  ERROR = { value = vim.log.levels.ERROR, icon = '󰅚' },
  none = {},
}

---@param level? lib.notify.Level
---@return string
function M.name(level)
  if level == nil then
    return 'INFO'
  end
  if type(level) == 'number' then
    for name, info in pairs(M) do
      if type(info) == 'table' and info.value == level then
        return name
      end
    end
    return 'INFO'
  end
  local name = tostring(level)
  return name:lower() == 'none' and 'none' or name:upper()
end

return M
