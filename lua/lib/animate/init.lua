---@class lib.animate
---@overload fun(from: number, to: number, callback: lib.animate.callback, opts?: lib.animate.Opts): lib.animate.Animation
---@type lib.animate
local M = setmetatable({}, {
  __call = function(t, ...)
    return t.add(...)
  end,
})

local Config = require('lib.animate.config')
local Animation = require('lib.animate.animation')
local state = require('lib.animate.state')

---@param opts? lib.animate.Config
---@return lib.animate
function M.setup(opts)
  Config.setup(opts)
  return M
end

---@param opts? { name?: string, buf?: number }
---@return boolean
function M.enabled(opts)
  opts = opts or {}
  if opts.name and not M.enabled({ buf = opts.buf }) then
    return false
  end
  local key = 'core_animate' .. (opts.name and ('_' .. opts.name) or '')
  local ok, value = pcall(function()
    return vim.b[opts.buf or 0][key]
  end)
  if ok and value ~= nil then
    return value
  end
  return vim.g[key] ~= false
end

---@param id number|string
function M.del(id)
  local animation = state.get(id)
  if animation then
    animation:stop()
    state.remove(id)
  end
end

---@param from number
---@param to number
---@param callback lib.animate.callback
---@param opts? lib.animate.Opts
---@return lib.animate.Animation
function M.add(from, to, callback, opts)
  return Animation.new(opts):start(from, to, callback)
end

M.Animation = Animation
M.easing = require('lib.animate.easing')

return M
