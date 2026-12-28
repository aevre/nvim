local M = {}

---@param names string[]
---@param dir string
---@return boolean
function M.has_config(names, dir)
  return #vim.fs.find(names, {
    path = dir,
    upward = true,
    stop = vim.uv.os_homedir(),
  }) > 0
end

return M
