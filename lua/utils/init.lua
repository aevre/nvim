---@class utils
---@field keymap utils.keymap
---@field lsp utils.lsp
---@field shell utils.shell
---@field project utils.project
---@field buffer utils.buffer
---@field log utils.log
local M = {}

-- 模块懒加载
setmetatable(M, {
  __index = function(t, k)
    local ok, module = pcall(require, 'utils.' .. k)
    if ok then
      t[k] = module
      return module
    end
    error("Utils module '" .. k .. "' not found")
  end,
})

--- 检查是否为 Windows 系统
---@return boolean 是否为 Windows
M.is_win = function()
  return vim.uv.os_uname().sysname:find('Windows') ~= nil
end

return M
